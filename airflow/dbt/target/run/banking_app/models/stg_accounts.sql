
  
  create view "warehouse"."main"."stg_accounts__dbt_tmp" as (
    -- One row per change event. Deduplication to current state happens in silver,
-- after the event_date filter, so a daily run only reads recent bronze folders.
select cast(coalesce(after.id, before.id) as uuid) as id
    , cast(after.balance as numeric(38, 2)) as balance
    , after.status as status
    , after.account_type as account_type
    , cast(after.created_at as timestamp) as created_at
    , cast(after.updated_at as timestamp) as updated_at
    , after.iban as iban
    , case when op = 'd' then 1 else 0 end as is_deleted
    , op as op
    -- Postgres's commit order; set on every event, deletes included
    , source.lsn as lsn
    -- the bronze folder the event sits in; filtering on it lets DuckDB skip folders
    , event_date as event_date
from read_parquet('s3://bronze/topics/transactions.public.accounts/event_date=*/*.parquet', hive_partitioning=true, union_by_name=true)
  );
