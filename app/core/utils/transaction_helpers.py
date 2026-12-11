import asyncio
from datetime import datetime, timezone
from decimal import Decimal
import json
from typing import NamedTuple
import uuid

from app.core.database import schemas
from fastapi import Depends, status

from sqlmodel import Session, select, update

from app.api.routers import data_models
from app.core.database import session
from app.api.utils import oauth2

from app.core.database.schemas import (
    AccountType,
    Direction,
    User,
    Account,
    AccountHolder,
    Transaction,
    TxnStatus,
    TxnType,
    UserAccountActivity,
)

def insert_transaction(
    *,
    transaction: data_models.TransactionBase,
    idempotency_key: str,
    session: session.SessionDep,
    current_user_id: str,
):

    transaction = schemas.Transaction(
        idempotency_key=idempotency_key,
        initiated_by=current_user_id,
        account_id=transaction.account_id,
        txn_type=transaction.transaction_type,
        amount=transaction.amount,
        currency=transaction.currency,
        description=transaction.description,
        destination_account_iban=transaction.target_account_iban,
    )
    session.add(transaction)
    session.commit()
    session.refresh(transaction)

    return transaction.id


def log_account_activity(
    activity: str,
    activity_outcome: str,
    session: session.SessionDep,
    user_id: str,
    outcome_reason: str = "",
):
    accountactivity = schemas.UserAccountActivity(
        initiated_by=user_id,
        activity=activity,
        activity_outcome=activity_outcome,
        outcome_reason=outcome_reason,
    )
    session.add(accountactivity)
    session.commit()
    session.refresh(accountactivity)


async def wait_for_fraud_result(
    redis_client, transaction_id: str, timeout: float = 2.0
):
        
    channel = key

    # 1. Maybe the consumer already finished before we even started waiting
    existing = await redis_client.get(key)
    if existing is not None:
        return json.loads(existing)

    # 2. Not there yet — subscribe BEFORE doing anything else, so we can't
    #    miss a publish that happens while we're setting up
    pubsub = redis_client.pubsub()
    await pubsub.subscribe(channel)
    try:
        # 3. Re-check the key now that we're subscribed. This closes the
        #    gap between step 1's GET and step 2's SUBSCRIBE actually
        #    registering — without this, a publish landing in exactly
        #    that gap would be missed by both the GET and the listen().
        existing = await redis_client.get(key)
        if existing is not None:
            return json.loads(existing)

        # 4. Now actually wait, bounded by a timeout
        async with asyncio.timeout(timeout):
            async for message in pubsub.listen():
                if message["type"] != "message":
                    continue
                return json.loads(message["data"])
    except TimeoutError:
        return None  # caller falls back to 202 Accepted + client polls GET /transactions/{id}
    finally:
        await pubsub.unsubscribe(channel)
        await pubsub.close()
        

class Settlement(NamedTuple):
    """
    The outcome of settling one transaction, plus what the caller needs in
    order to report it: the idempotency key, so the cached response can be
    rewritten under the key the next retry will look under, and the failure
    reason, so the client is told why rather than just that it failed.
    """

    status: TxnStatus
    idempotency_key: str
    failure_reason: str | None


def settle_transaction(
    session: Session, transaction_id: uuid.UUID | str, fraud_flag: int
) -> Settlement | None:
    """
    Apply the fraud verdict to a pending transaction: post the ledger and mark
    it completed, or mark it failed. Commits. Returns None when there was
    nothing to do — the transaction doesn't exist, or someone already settled it.

    The row is locked and re-checked for PENDING before anything is written,
    because this runs from a Kafka consumer. Delivery is at-least-once, and the
    upsert-kafka sink re-emits a row every time a transaction's 30-minute login
    aggregate changes, so the same transaction id genuinely does arrive more
    than once. Without this guard each arrival would post another balanced pair
    of ledger entries and move the balance again — the ledger would still
    balance, which is exactly what makes the bug hard to spot.
    """
    transaction_id = uuid.UUID(str(transaction_id))

    txn = session.exec(
        select(Transaction).where(Transaction.id == transaction_id).with_for_update()
    ).one_or_none()

    if txn is None or txn.status != TxnStatus.PENDING:
        return None

    # Captured now: after a rollback below the instance is expired, and
    # re-reading it would mean another query.
    idempotency_key = txn.idempotency_key

    if fraud_flag == 1:
        reason = "Fraudulent transaction."
        txn.status = TxnStatus.FAILED
        txn.failure_reason = reason
        session.commit()
        return Settlement(TxnStatus.FAILED, idempotency_key, reason)

    try:
        post_ledger_entries(session, txn)
    except InsufficientFunds as exc:
        # Nothing has actually been written — the funds check runs before the
        # first entry — but roll back anyway so the FAILED flip can't inherit a
        # half-applied unit of work, then re-apply it on a clean transaction.
        session.rollback()
        reason = str(exc)
        session.exec(
            update(Transaction)
            .where(Transaction.id == transaction_id)
            .values(status=TxnStatus.FAILED, failure_reason=reason)
        )
        session.commit()
        return Settlement(TxnStatus.FAILED, idempotency_key, reason)

    txn.status = TxnStatus.COMPLETED
    txn.completed_at = datetime.now(timezone.utc)
    session.commit()
    return Settlement(TxnStatus.COMPLETED, idempotency_key, None)


def transaction_response(
    txn_status: TxnStatus | str,
    failure_reason: str | None = None,
    transaction_id: uuid.UUID | str | None = None,
) -> tuple[int, dict]:
    """
    Map a transaction status onto the HTTP status and body used to report it.

    Kept in one place because three callers have to agree: the POST when its
    wait resolves, the GET a poller hits, and the fraud consumer when it writes
    the cached idempotent response. If they drift, a client gets one answer
    live and a different one when it retries the same idempotency key.
    """
    if txn_status == TxnStatus.COMPLETED:
        return status.HTTP_200_OK, {"message": "Transaction completed successfully."}

    if txn_status == TxnStatus.FAILED:
        return status.HTTP_400_BAD_REQUEST, {
            "message": "Transaction failed.",
            "reason": failure_reason,
        }

    # Still PENDING: scoring hasn't landed yet. Not an error — the client is
    # given the handle and polls.
    body = {"message": "Transaction is still processing.", "status": TxnStatus.PENDING}
    if transaction_id is not None:
        body["transaction_id"] = str(transaction_id)
        body["poll_url"] = f"/transactions/{transaction_id}"
    return status.HTTP_202_ACCEPTED, body