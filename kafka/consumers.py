import asyncio
import json
import os

import pandas as pd
import xgboost as xgb
from aiokafka import AIOKafkaConsumer
from aiokafka.errors import KafkaConnectionError
from sqlmodel import Session

from app.core.database.connection import engine
from app.core.utils import ledger_processing, transaction_helpers
from app.core.utils.idempotency import idempotency_manager
from app.core.utils.redis_clients import async_redis
from kafka import failed_login_attempts
from ml.train_fraud_model import featurize

# defaults to the host-facing listener for running this locally;
# override with KAFKA_BOOTSTRAP_SERVERS=kafka:19092 when run inside a container
BOOTSTRAP_SERVERS = os.environ.get("KAFKA_BOOTSTRAP_SERVERS", "localhost:9092")
# Wait between attempts to reach Kafka at startup: starts at the first value,
# doubles after each failure, and never exceeds the second.
START_RETRY_FIRST_DELAY_SECONDS = 1
START_RETRY_MAX_DELAY_SECONDS = 30

class CustomConsumer:
    def __init__(self, topic: str, group_id: str):
        self.group_id = group_id
        self.consumer = AIOKafkaConsumer(
        topic,  # Debezium topic format: <topic.prefix>.<schema>.<table>
        bootstrap_servers=BOOTSTRAP_SERVERS,
        group_id=group_id,  # Consumer Group ID
        auto_offset_reset="earliest",          # Read from beginning if new group
        enable_auto_commit=True)
    
    async def _start(self):
        """
        Start the consumer, retrying until Kafka is reachable.

        """
        delay = START_RETRY_FIRST_DELAY_SECONDS
        attempt = 1
        while True:
            try:
                await self.consumer.start()
                return
            except KafkaConnectionError as exc:
                print(f"[{self.group_id}] Kafka not reachable at {BOOTSTRAP_SERVERS} "
                      f"(attempt {attempt}): {exc}. Retrying in {delay}s.")
            await asyncio.sleep(delay)
            delay = min(delay * 2, START_RETRY_MAX_DELAY_SECONDS)
            attempt += 1

    async def _consume_messages(self):
        await self._start()
        try:
            print("Listening for CDC events from PostgreSQL...")
                
            async for msg in self.consumer:
                await self._process_message(msg)
                    
        finally:
            await self.consumer.stop()
            print("Stopped consumer.")
    
    async def _process_message(self, payload):
        pass

class FraudDetectionConsumer(CustomConsumer):
    def __init__(self, topic, group_id, model):
        super().__init__(topic, group_id)
        self.model = model
        
    def _settle(self, transaction_id: str, fraud_flag: int):
        """
        The blocking database half of settlement, run off the event loop.

        psycopg2 is synchronous and this holds a row lock while it posts the
        ledger, so calling it inline would stall the event loop — and with it
        every other consumer sharing this process — for the whole round trip.
        """
        with Session(engine) as session:
            return ledger_processing.settle_transaction(session, transaction_id, fraud_flag)
    
    async def _process_message(self, msg):
        # Reads Debezium's change events for the transactions table directly.
        # The worker runs with schemas.enable=true, so every message is
        # {"schema": ..., "payload": {"before", "after", "op", ...}}.
        if msg.value is None:
            return
        try:
            payload = json.loads(msg.value.decode("utf-8"))["payload"]
            if payload["op"] != "c":
                return
            txn = payload["after"]
            transaction_id = txn["id"]
            failed_logins = await failed_login_attempts.count_failed_logins(
                async_redis, txn["initiated_by"]
            )
            record = [{"transaction_type": txn["txn_type"],
                       "amount": float(txn["amount"]),
                       "login_attempts_last_30min": failed_logins}]
            features = featurize(pd.DataFrame(record))
            fraud_flag = int(self.model.predict(features)[0])
        except Exception as exc:
            # One malformed event shouldn't stop fraud scoring for every
            # transaction behind it. The transaction stays pending.
            print(f"SCORING FAILED for message at offset {msg.offset}: {exc!r}")
            return
        print(f"scored {transaction_id}: {failed_logins} failed logins in 30 min -> fraud_flag {fraud_flag}")

        try:
            settlement = await asyncio.to_thread(
                self._settle, transaction_id, fraud_flag
            )
        except Exception as exc:
            # Swallowed on purpose: one unsettleable transaction shouldn't tear
            # down the consumer and stall every transaction behind it. The row
            # stays PENDING.
            print(f"SETTLEMENT FAILED for transaction {transaction_id}: {exc!r}")
            return

        if settlement is None:
            print(f"Transaction {transaction_id} already settled; skipping.")
            return

        print(f"Transaction {transaction_id} settled as {settlement.status}")

        # The cached idempotent response is written before the signal, so a
        # client that retries the POST the instant it sees the result gets the
        # settled answer rather than a stale 409 "currently processing".
        status_code, body = transaction_helpers.transaction_response(
            settlement.status, settlement.failure_reason, transaction_id=transaction_id
        )
        await idempotency_manager.cache_response(
            redis_key=idempotency_manager.redis_key(settlement.idempotency_key),
            status=settlement.status.upper(),
            status_code=status_code,
            response_body=body,
        )

        key = f"fraud_result:{transaction_id}"
        await async_redis.set(key, json.dumps(fraud_flag), ex=300)
        await async_redis.publish(key, json.dumps(fraud_flag))

class CDC_Ledger_Consumer(CustomConsumer):
    async def _process_message(self, msg):
        pass

class S3_Sink_Consumer(CustomConsumer):
    async def _process_message(self, msg):
        pass
        



async def main():
    model = xgb.XGBClassifier()
    model.load_model("ml/models/fraud_model.json")
    fraud_consumer = FraudDetectionConsumer("transactions.public.transactions", group_id="fraud_scoring_group", model=model)
    
    ledger_consumer = CDC_Ledger_Consumer("transactions.public.transactions", group_id="analytics_ingestion_group")
    
    await asyncio.gather(
        fraud_consumer._consume_messages(),
        ledger_consumer._consume_messages()
    )


if __name__ == "__main__":
    asyncio.run(main())