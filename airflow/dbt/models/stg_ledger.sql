-- One row per change event. Deduplication to current state happens in silver,
-- after the event_date filter, so a daily run only reads recent bronze folders.
-- id stays a BIGINT: ledger_entries uses an identity column, not a UUID
select coalesce(after.id, before.id) as id
    , after.transaction_id as transaction_id
    , after.account_iban as account_iban
    , after.direction as direction
    , cast(after.amount as numeric(38, 2)) as amount
    , cast(after.balance_after as numeric(38, 2)) as balance_after
    , cast(after.created_at as timestamp) as created_at
    , case when op = 'd' then 1 else 0 end as is_deleted
    , op as op
    -- Postgres's commit order; set on every event, deletes included
    , source.lsn as lsn
    -- the bronze folder the event sits in; filtering on it lets DuckDB skip folders
    , event_date as event_date
from {{ source('minio_raw', 'ledger_entries') }};
