# Banking App Data Architecture

The primary aim of this project is to understand and implement the kind of data architecture behind modern applications that deal with large volumes of data and transactions, such as banking, e-commerce and delivery apps. A secondary aim is to learn how to use AI in data engineering workflows.

I am building it in stages, so some parts of the architecture below are working and some are still planned. The [Project status](#project-status) table shows exactly where things are.

## Contents

- [Banking App Data Architecture](#banking-app-data-architecture)
  - [Contents](#contents)
  - [Project status](#project-status)
  - [Architecture](#architecture)
  - [Transaction lifecycle](#transaction-lifecycle)
  - [Data modelling](#data-modelling)
  - [Change data capture](#change-data-capture)
  - [The lakehouse layers](#the-lakehouse-layers)
  - [Design decisions](#design-decisions)
  - [Fraud detection model](#fraud-detection-model)
  - [Testing, observability and load testing](#testing-observability-and-load-testing)
  - [Using AI in the pipeline](#using-ai-in-the-pipeline)
  - [Deployment](#deployment)

## Project status

| Component | Status | Notes |
| :--- | :--- | :--- |
| FastAPI app: registration, login, JWT auth | ✅ Built | Registration creates the user, an account and the account-holder link. Every login attempt (success or failure) is logged. |
| Transactional schema (PostgreSQL + SQLModel) | ✅ Built | Users, accounts, account holders, login activity, transactions and a double-entry ledger. |
| Redis idempotency layer | ✅ Built | Wired into the `/transactions` endpoint. |
| Transaction processing | ✅ Built | Deposits, withdrawals and transfers post balanced double-entry ledger rows under a row lock, and settle the transaction in the same commit. |
| Alembic migrations | ✅ Built |  A `migrate` service runs `alembic upgrade head` to completion before anything that needs the tables starts.  |
| Debezium CDC into Kafka | ✅ Built | All six tables streamed from the WAL through a publication created by an Alembic revision.  |
| Apache Flink job | ✅ Built | `create_enriched_stream.py` joins login activity to transactions. Runs on a Flink session cluster in Compose and checkpoints every 30 seconds — see [Design decisions](#design-decisions). |
| Fraud detection model | ✅ Trained | XGBoost trained on a synthetic dataset. |
| Fraud scoring consumer | ✅ Built | Scores the enriched stream, settles the transaction and caches the idempotent response. Runs as the `consumers` Compose service and restarts if it dies. |
| MinIO (S3) bronze layer | ✅ Built | MinIO AIStor. A Confluent S3 sink connector writes CDC events to the `bronze` bucket as Snappy-compressed Parquet, partitioned by `event_date`. Verified landing for all six tables. |
| Docker Compose stack | ✅ Built |  |
| pgAdmin | ✅ Built | Server connection and `.pgpass` are generated from `.env` via Compose `configs`, so there is nothing to click through on first run. |
| dbt on DuckDB | ✅ Built | dbt reads the bronze Parquet in place from MinIO. All six tables are declared as sources and verified readable; the staging, silver and gold models are still to do. See [The lakehouse layers](#the-lakehouse-layers). |
| Airflow batch pipeline | 📋 Planned | |
| Tests, CI/CD, Terraform, cloud hosting | 📋 Planned | |
| Observability and Locust load testing | 📋 Planned | |
| AI features | 📋 Planned | See [Using AI in the pipeline](#using-ai-in-the-pipeline). |

## Architecture

<img width="702" height="642" alt="Architecture diagram of the banking app data platform" src="https://github.com/user-attachments/assets/f8baf9b2-9a32-4d01-ab64-d70b53c71450" />

<!-- TODO: redraw. Flink as a cluster service is accurate again, but the diagram still shows MinIO/dbt as planned and predates the DuckDB decision and the Kafka Connect S3 sink. -->

- **FastAPI app:** An API with endpoints for user registration, login, viewing accounts and initiating banking transactions (deposits, withdrawals and transfers). Endpoints are protected with OAuth2 and JWT tokens. A Locust file will send simulated traffic to the app to test the latency and load handling of the architecture.
- **PostgreSQL:** The transactional (OLTP) database for the app. Runs with `wal_level=logical` so Debezium can read the write-ahead log.
- **Redis cache:** Used to make transactions idempotent. When a transaction comes in, the app checks Redis for the same idempotency key. If it isn't there, the key is locked and the transaction is inserted into Postgres with status `pending`. If a request with the same key and payload arrives again, it is not processed a second time; if the payload has changed under the same key, it is rejected. Once a transaction is processed, the result is cached for 24 hours so retries get the same response straight away. Redis pub/sub is also how the fraud consumer wakes a waiting request.
- **Apache Kafka + Debezium:** This keeps transaction processing from slowing down the app. Debezium reads Postgres' WAL and streams changes to Kafka as an event stream. Kafka runs in KRaft mode, so there is no ZooKeeper.
- **Kafka Connect:** Runs two connectors — the Debezium Postgres source, and a Confluent S3 sink that writes every CDC topic into the MinIO `bronze` bucket. The worker registers both connectors itself on startup, and its health check only passes once both are running.
- **Apache Flink:** Joins login activity to transactions to produce a `login_attempts_last_30min` count per transaction, which is a feature the fraud model needs. The output goes to the `transaction_login_attempts` topic through an `upsert-kafka` sink. The job runs on a Flink session cluster (a jobmanager and a taskmanager) in Compose.
- **Fraud consumer:** Reads the enriched stream, scores each transaction with the XGBoost model, then posts the ledger and settles the transaction. It is the single writer for settlement.
- **MinIO (S3):** The bronze layer of the lakehouse, running the AIStor edition. Raw CDC events land here as Parquet so the analytical side reads from object storage instead of putting load on the transactional database.
- **DuckDB + dbt:** Models bronze into silver and gold. DuckDB reads the bronze Parquet directly out of MinIO over `httpfs`. The sources are in place; the silver and gold models are next.
- **Airflow:** Will orchestrate the batch runs.

## Transaction lifecycle

```mermaid
sequenceDiagram
    participant C as Client
    participant A as FastAPI
    participant R as Redis
    participant P as PostgreSQL
    participant D as Debezium
    participant K as Kafka
    participant FL as Flink
    participant F as Fraud consumer

    C->>A: POST /transactions (Idempotency-Key)
    A->>R: SET key NX (status PROCESSING, payload hash)
    alt key already exists
        R-->>A: cached result or 409 / 400
        A-->>C: replay cached response
    else new key
        A->>P: pre-flight checks, INSERT transaction (pending)
        P-->>D: change written to WAL
        D->>K: event on transactions.public.transactions
        K->>FL: join to login activity
        FL->>K: enriched row on transaction_login_attempts
        K->>F: consume enriched row
        F->>F: score with XGBoost model
        F->>P: post ledger entries, settle transaction
        F->>R: cache response, then PUBLISH verdict
        alt verdict arrives in time
            R-->>A: verdict
            A-->>C: 200 / 400 with the settled status
        else still scoring
            A-->>C: 202 Accepted + transaction id
            C->>A: GET /transactions/{id}
        end
    end
```

The API waits a short while for a verdict. If one arrives, it re-reads the transaction row and reports its real status, because the consumer has already committed by the time it publishes. If no verdict arrives, the API returns `202 Accepted` with the transaction id and the client polls `GET /transactions/{id}`. The idempotency lock is deliberately **not** released in that case: the key really is still processing, so a retried `POST` correctly gets a `409` rather than inserting a second transaction for the same intent.

Settlement lives in the consumer rather than the request handler so that a client giving up never leaves a transaction stuck `pending` with nothing to finish it.

## Data modelling

<!--
TODO (Laibah): transactional and analytical database modelling section.


-->

## Change data capture

Debezium reads the WAL through a publication the project creates itself (`publication.autocreate.mode=disabled`), with `SELECT` granted to a dedicated `debezium` replication user on only the tables it needs. Both come from Alembic revision `3e8fc76400cc`.

A few connector settings are load-bearing:

- **`decimal.handling.mode=string`** — money arrives as `"100.00"`, a string. The alternatives are a lossy `double` or an unreadable base64 `bytes`, both of which would undo the point of storing `NUMERIC(18,2)`. The cost is that every analytical model has to cast explicitly.
- **`REPLICA IDENTITY FULL`** on the mutable tables, so an update event carries the complete previous row in `before`. That makes an account's prior balance available for free, instead of only being derivable by replaying the whole ledger. It is not set on `ledger_entries` or `user_accountactivity`, which are append-only, nor on `transactions`, which is the highest-write table and whose status transitions are already recoverable from the ordered event stream.
- **`tombstones.on.delete=false`** — a delete arrives as a single `op: "d"` event with `before` populated, instead of that event plus a separate null-valued tombstone. Paired with `behavior.on.null.values=ignore` on the sink, this is what makes deletes visible in bronze at all.
- **`column.exclude.list=public.users.password_hash`** — password hashes are dropped at the source and never enter Kafka or object storage.
- **`CONNECT_VALUE_CONVERTER_SCHEMAS_ENABLE=true`** on the Connect worker — the S3 sink can only write Parquet when every record carries its schema, so each Kafka message is wrapped as `{"schema": {...}, "payload": {before, after, op, ...}}`. The Flink job reads raw message bytes, so its table definitions go through that `payload` wrapper. Bronze never sees the wrapper, because the sink turns the schema into Parquet columns.

## The lakehouse layers

**Bronze** is the raw CDC event log in MinIO: Snappy-compressed Parquet, a new file per topic every 60 seconds (or every 100,000 records, whichever comes first), Hive-partitioned as `event_date=YYYY-MM-DD`. Each row is the full Debezium envelope, because there is no `ExtractNewRecordState` transform, so `op`, `before`, `after`, `source` and `ts_ms` are top-level columns:

```text
op | before                 | after                    | source            | ts_ms | event_date
u  | {..., balance: "0.00"} | {..., balance: "100.00"} | {lsn, txId, ...}  | ...   | 2026-11-26
```

**Silver** will be built with dbt on DuckDB. DuckDB reads MinIO natively over `httpfs`, so each bronze table is declared as an external source and read in place.

```yaml
sources:
  - name: minio_raw
    tables:
      - name: transactions
        config:
          external_location: "read_parquet('s3://bronze/topics/transactions.public.transactions/event_date=*/*.parquet', hive_partitioning=true, union_by_name=true)"
```

`union_by_name` is there because the sink runs with `schema.compatibility=NONE`, so files written before and after a column change disagree on columns, and the scan would fail without it. The MinIO credentials reach DuckDB through an S3 secret in the project-local `dbt/profiles.yml`. All six sources are declared and verified readable, and `stg_transactions` is a smoke-test view over the raw envelope. The staging, silver and gold models are next.


Two consequences of bronze being an event log rather than a snapshot:

- Current state is a window function, not a `SELECT *` — `row_number() over (partition by id order by ts_us desc) = 1`.
- `op = 'd'` rows have to be kept and projected as a soft-delete flag. Filtering them out in the `WHERE` clause would resurrect a deleted row's last surviving update as live.

**Gold** will be the aggregate tables the AI features query.

## Design decisions

- **Change data capture instead of writing to Kafka from the app.** If the app wrote to Postgres and Kafka separately, one write could succeed and the other fail, leaving the two out of sync. With Debezium reading the WAL, Kafka only ever sees changes that were actually committed to the database.
- **Alembic as the single schema owner.** See [Database migrations](#database-migrations).
- **Two layers of duplicate protection.** Redis catches duplicate requests quickly, before they touch the database. A unique constraint on `(initiated_by, idempotency_key)` in Postgres catches anything that slips through, for example if the Redis key has expired.
- **Hashing the request body.** The idempotency layer stores a SHA-256 hash of the payload with the key. If a client reuses a key with a different body, the request is rejected instead of silently returning the old result.
- **The consumer is the single writer for settlement.** The request handler never posts the ledger itself, even when a verdict arrives while it is still waiting — it re-reads the row instead. Two settlement paths racing on the same transaction is exactly the thing worth avoiding.
- **Named volumes rather than bind mounts.** This reverses an earlier decision. Bind-mounting to `~/banking-app-volumes` kept the Postgres data where I could read it, but it also meant the container inherited host file ownership, and a bind mount hides whatever the image ships at that path. Named volumes pre-populate from the image and are what `docker compose down -v` is scoped to, which makes a deliberate reset a one-liner. The data is still reachable — `docker compose exec` — just not from Finder.

- **Bronze as Parquet rather than JSON.** Parquet is columnar, compressed and typed, so DuckDB reads only the columns a model needs instead of parsing every JSON line. The cost is that the Connect worker has to run with converter schemas enabled — see [Change data capture](#change-data-capture).
- **MinIO AIStor rather than the community image.** MinIO's community edition is source-only now and its public container images were withdrawn. AIStor needs a license file, mounted from `minio/minio.license` (gitignored). The AIStor image ships `mc`, so the `createbuckets` one-shot reuses the same image instead of pulling another one.
- **A separate store for batch analytics.** Batch pipelines read from MinIO rather than the production database, so analytics never competes with live transactions.
- **Least-privilege CDC.** Debezium connects as its own replication user with `SELECT` on only the tables it needs, through a publication I create myself.
- **Kafka in KRaft mode.** Kafka 4 runs without ZooKeeper, so there is one fewer service to run and configure.
- **Saving the model in XGBoost's native format.** The model is saved as JSON rather than pickle, so it isn't tied to the exact library version used to train it. The feature schema is saved alongside it, because new transactions have to be one-hot encoded with the same categories in the same order.

## Fraud detection model

Real fraud data isn't available, so the model is trained on a synthetic dataset of 20,000 transactions generated with Faker and NumPy (`ml/generate_dataset.py`).

- **Features:** transaction amount, transaction type, customer age, occupation and number of login attempts in the last 30 minutes.
- **Label rule:** a transaction is fraud when there is an unusually high number of login attempts (more than 5 in 30 minutes) **and** an unusually high amount (over 5,000). Either one alone is not fraud.
- **Class balance:** about 6% of rows are drawn from an "attack-shaped" pattern (a burst of logins before a large transaction), so there are enough fraud examples to train and evaluate on.
- **Model:** an XGBoost classifier (100 trees, max depth 4) with an 80/20 stratified train/test split (`ml/train_fraud_model.py`).

**Results:**

<!-- TODO: paste the classification report and confusion matrix printed by train_fraud_model.py -->

Because the labels come from a fixed rule, the model should score almost perfectly. That is expected and isn't the point. The focus of this project is the pipeline around the model: getting live features (such as login attempts from Flink) to the consumer, scoring each transaction in real time, and acting on the result.


## Testing, observability and load testing

These are planned:

- **Tests:** unit tests for the idempotency manager and the ledger helpers, and integration tests that run a transaction through the whole pipeline.
- **Observability:** pipeline and consumer metrics with Grafana / OpenTelemetry.
- **Load testing:** a Locust file sending simulated traffic to measure latency and throughput. I will add the results here.

## Using AI in the pipeline

This is the secondary aim of the project and is planned for once the core pipeline is finished:

- **Natural-language questions over metrics:** ask questions in plain English and have them answered from the gold tables.
- **Pipeline failure diagnosis:** an agent that reads pipeline errors, works out the likely cause and suggests a fix as a pull request.

## Deployment

- **Docker:** Every service runs in its own container, orchestrated locally with Docker Compose. Services start in dependency order using health checks and completion gates.
- **Terraform:** Planned, to provision the cloud infrastructure as code.
- **GitHub Actions:** Planned, for running tests and deploying on every push.
- **Cloud hosting:** Planned, on AWS.

