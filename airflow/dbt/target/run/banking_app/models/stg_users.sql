
  
  create view "warehouse"."main"."stg_users__dbt_tmp" as (
    -- One row per change event. Deduplication to current state happens in silver,
-- after the event_date filter, so a daily run only reads recent bronze folders.
-- password_hash is not here: it is excluded at the CDC source and never reaches bronze.
select cast(coalesce(after.id, before.id) as uuid) as id
    , after.email as email
    , after.phone_number as phone_number
    , after.first_name as first_name
    , after.last_name as last_name
    -- Debezium sends a DATE as the number of days since 1970-01-01
    , date '1970-01-01' + after.date_of_birth as date_of_birth
    , after.address as address
    , after.status as status
    , cast(after.created_at as timestamp) as created_at
    , cast(after.updated_at as timestamp) as updated_at
    , case when op = 'd' then 1 else 0 end as is_deleted
    , op as op
    -- Postgres's commit order; set on every event, deletes included
    , source.lsn as lsn
    -- the bronze folder the event sits in; filtering on it lets DuckDB skip folders
    , event_date as event_date
from read_parquet('s3://bronze/topics/transactions.public.users/event_date=*/*.parquet', hive_partitioning=true, union_by_name=true)
  );
