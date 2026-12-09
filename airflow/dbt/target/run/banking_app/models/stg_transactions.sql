
  
  create view "warehouse"."main"."stg_transactions__dbt_tmp" as (
    -- One row per change event. Deduplication to current state happens in silver,
-- after the event_date filter, so a daily run only reads recent bronze folders.
select cast(coalesce(after.id, before.id) as uuid) as id
    , after.idempotency_key as idempotency_key
    , after.initiated_by as initiated_by
    , after.account_id as account_id
    , after.txn_type as txn_type
    , after.status as status
    , cast(after.amount as numeric(38, 2)) as amount
    , after.currency as currency
    , after.destination_account_iban as destination_account_iban
    , after.description as description
    , after.failure_reason as failure_reason
    , after.reverse_transaction_id as reverse_transaction_id
    , cast(after.created_at as timestamp) as created_at
    , cast(after.updated_at as timestamp) as updated_at
    , cast(after.completed_at as timestamp) as completed_at
    , case when op = 'd' then 1 else 0 end as is_deleted
    , op as op
    -- Postgres's commit order; set on every event, deletes included
    , source.lsn as lsn
    -- the bronze folder the event sits in; filtering on it lets DuckDB skip folders
    , event_date as event_date
from read_parquet('s3://bronze/topics/transactions.public.transactions/event_date=*/*.parquet', hive_partitioning=true, union_by_name=true)
  );
