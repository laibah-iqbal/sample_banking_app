
  
  create view "warehouse"."main"."stg_accountholders__dbt_tmp" as (
    -- One row per change event. Deduplication to current state happens in silver,
-- after the event_date filter, so a daily run only reads recent bronze folders.
-- Composite primary key (user_id, account_id), so both columns identify a row.
select cast(coalesce(after.user_id, before.user_id) as uuid) as user_id
    , coalesce(after.account_id, before.account_id) as account_id
    , after.relationship as relationship
    , cast(after.created_at as timestamp) as created_at
    , cast(after.updated_at as timestamp) as updated_at
    , case when op = 'd' then 1 else 0 end as is_deleted
    , op as op
    -- Postgres's commit order; set on every event, deletes included
    , source.lsn as lsn
    -- the bronze folder the event sits in; filtering on it lets DuckDB skip folders
    , event_date as event_date
from read_parquet('s3://bronze/topics/transactions.public.account_holders/event_date=*/*.parquet', hive_partitioning=true, union_by_name=true)
  );
