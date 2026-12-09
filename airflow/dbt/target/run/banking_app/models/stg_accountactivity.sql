
  
  create view "warehouse"."main"."stg_accountactivity__dbt_tmp" as (
    -- One row per change event. Deduplication to current state happens in silver,
-- after the event_date filter, so a daily run only reads recent bronze folders.
select cast(coalesce(after.id, before.id) as uuid) as id
    , after.initiated_by as initiated_by
    , after.activity as activity
    , after.activity_outcome as activity_outcome
    , after.outcome_reason as outcome_reason
    , cast(after.created_at as timestamp) as created_at
    , case when op = 'd' then 1 else 0 end as is_deleted
    , op as op
    -- Postgres's commit order; set on every event, deletes included
    , source.lsn as lsn
    -- the bronze folder the event sits in; filtering on it lets DuckDB skip folders
    , event_date as event_date
from read_parquet('s3://bronze/topics/transactions.public.user_accountactivity/event_date=*/*.parquet', hive_partitioning=true, union_by_name=true)
  );
