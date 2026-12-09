-- created_at: 2026-12-01T19:04:21.041635588+00:00
-- finished_at: 2026-12-01T19:04:21.047123922+00:00
-- elapsed: 5ms
-- outcome: success
-- dialect: duckdb
-- node_id: not available
-- query_id: not available
-- desc: list_relations_in_parallel
SELECT table_catalog, table_schema, table_name, table_type FROM information_schema.tables WHERE table_schema = 'main_gold' AND lower(table_catalog) = lower('warehouse');

-- created_at: 2026-12-01T19:04:21.041625047+00:00
-- finished_at: 2026-12-01T19:04:21.048181005+00:00
-- elapsed: 6ms
-- outcome: success
-- dialect: duckdb
-- node_id: not available
-- query_id: not available
-- desc: list_relations_in_parallel
SELECT table_catalog, table_schema, table_name, table_type FROM information_schema.tables WHERE table_schema = 'main_silver' AND lower(table_catalog) = lower('warehouse');

-- created_at: 2026-12-01T19:04:21.259964338+00:00
-- finished_at: 2026-12-01T19:04:21.262762172+00:00
-- elapsed: 2ms
-- outcome: success
-- dialect: duckdb
-- node_id: not available
-- query_id: not available
-- desc: execute adapter call
/* {"app": "dbt", "connection_name": "", "dbt_version": "2.0.0", "profile_name": "banking_app", "target_name": "dev"} */

    
    select schema_name
    from system.information_schema.schemata
    
    where lower(catalog_name) = '"warehouse"'
    
  
  ;

-- created_at: 2026-12-01T19:04:21.263309297+00:00
-- finished_at: 2026-12-01T19:04:21.263629922+00:00
-- elapsed: 320us
-- outcome: success
-- dialect: duckdb
-- node_id: not available
-- query_id: not available
-- desc: execute adapter call
/* {"app": "dbt", "connection_name": "", "dbt_version": "2.0.0", "profile_name": "banking_app", "target_name": "dev"} */

    
        select type from duckdb_databases()
        where lower(database_name)='warehouse'
        and type='sqlite'
    
  ;

-- created_at: 2026-12-01T19:04:21.263781338+00:00
-- finished_at: 2026-12-01T19:04:21.263965338+00:00
-- elapsed: 184us
-- outcome: success
-- dialect: duckdb
-- node_id: not available
-- query_id: not available
-- desc: execute adapter call
/* {"app": "dbt", "connection_name": "", "dbt_version": "2.0.0", "profile_name": "banking_app", "target_name": "dev"} */

    
    
        create schema if not exists "warehouse"."main"
    ;

-- created_at: 2026-12-01T19:04:21.264102880+00:00
-- finished_at: 2026-12-01T19:04:21.264308213+00:00
-- elapsed: 205us
-- outcome: success
-- dialect: duckdb
-- node_id: not available
-- query_id: not available
-- desc: execute adapter call
/* {"app": "dbt", "connection_name": "", "dbt_version": "2.0.0", "profile_name": "banking_app", "target_name": "dev"} */

    
        select type from duckdb_databases()
        where lower(database_name)='warehouse'
        and type='sqlite'
    
  ;

-- created_at: 2026-12-01T19:04:21.264379005+00:00
-- finished_at: 2026-12-01T19:04:21.264510505+00:00
-- elapsed: 131us
-- outcome: success
-- dialect: duckdb
-- node_id: not available
-- query_id: not available
-- desc: execute adapter call
/* {"app": "dbt", "connection_name": "", "dbt_version": "2.0.0", "profile_name": "banking_app", "target_name": "dev"} */

    
    
        create schema if not exists "warehouse"."main_gold"
    ;

-- created_at: 2026-12-01T19:04:21.264673005+00:00
-- finished_at: 2026-12-01T19:04:21.264920838+00:00
-- elapsed: 247us
-- outcome: success
-- dialect: duckdb
-- node_id: not available
-- query_id: not available
-- desc: execute adapter call
/* {"app": "dbt", "connection_name": "", "dbt_version": "2.0.0", "profile_name": "banking_app", "target_name": "dev"} */

    
        select type from duckdb_databases()
        where lower(database_name)='warehouse'
        and type='sqlite'
    
  ;

-- created_at: 2026-12-01T19:04:21.265016005+00:00
-- finished_at: 2026-12-01T19:04:21.265111422+00:00
-- elapsed: 95us
-- outcome: success
-- dialect: duckdb
-- node_id: not available
-- query_id: not available
-- desc: execute adapter call
/* {"app": "dbt", "connection_name": "", "dbt_version": "2.0.0", "profile_name": "banking_app", "target_name": "dev"} */

    
    
        create schema if not exists "warehouse"."main_silver"
    ;

-- created_at: 2026-12-01T19:04:21.363911422+00:00
-- finished_at: 2026-12-01T19:04:21.365175130+00:00
-- elapsed: 1ms
-- outcome: success
-- dialect: duckdb
-- node_id: model.banking_app.stg_accounts
-- query_id: not available
-- desc: get_relation > list_relations call
SELECT table_catalog, table_schema, table_name, table_type FROM information_schema.tables WHERE table_schema = 'main' AND lower(table_catalog) = lower('warehouse');

-- created_at: 2026-12-01T19:04:21.361635672+00:00
-- finished_at: 2026-12-01T19:04:21.365319547+00:00
-- elapsed: 3ms
-- outcome: success
-- dialect: duckdb
-- node_id: model.banking_app.stg_transactions
-- query_id: not available
-- desc: get_relation > list_relations call
SELECT table_catalog, table_schema, table_name, table_type FROM information_schema.tables WHERE table_schema = 'main' AND lower(table_catalog) = lower('warehouse');

-- created_at: 2026-12-01T19:04:21.362397338+00:00
-- finished_at: 2026-12-01T19:04:21.367179880+00:00
-- elapsed: 4ms
-- outcome: success
-- dialect: duckdb
-- node_id: model.banking_app.stg_accountholders
-- query_id: not available
-- desc: get_relation > list_relations call
SELECT table_catalog, table_schema, table_name, table_type FROM information_schema.tables WHERE table_schema = 'main' AND lower(table_catalog) = lower('warehouse');

-- created_at: 2026-12-01T19:04:21.362597630+00:00
-- finished_at: 2026-12-01T19:04:21.377147755+00:00
-- elapsed: 14ms
-- outcome: success
-- dialect: duckdb
-- node_id: model.banking_app.stg_accountactivity
-- query_id: not available
-- desc: get_relation > list_relations call
SELECT table_catalog, table_schema, table_name, table_type FROM information_schema.tables WHERE table_schema = 'main' AND lower(table_catalog) = lower('warehouse');

-- created_at: 2026-12-01T19:04:21.371813963+00:00
-- finished_at: 2026-12-01T19:04:21.419242172+00:00
-- elapsed: 47ms
-- outcome: success
-- dialect: duckdb
-- node_id: model.banking_app.stg_accountholders
-- query_id: not available
-- desc: execute adapter call
/* {"app": "dbt", "dbt_version": "2.0.0", "node_id": "model.banking_app.stg_accountholders", "profile_name": "banking_app", "target_name": "dev"} */

  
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
;

-- created_at: 2026-12-01T19:04:21.420736172+00:00
-- finished_at: 2026-12-01T19:04:21.423636713+00:00
-- elapsed: 2ms
-- outcome: success
-- dialect: duckdb
-- node_id: model.banking_app.stg_accountholders
-- query_id: not available
-- desc: execute adapter call
/* {"app": "dbt", "dbt_version": "2.0.0", "node_id": "model.banking_app.stg_accountholders", "profile_name": "banking_app", "target_name": "dev"} */
alter view "warehouse"."main"."stg_accountholders" rename to "stg_accountholders__dbt_backup";

-- created_at: 2026-12-01T19:04:21.368391130+00:00
-- finished_at: 2026-12-01T19:04:21.425450880+00:00
-- elapsed: 57ms
-- outcome: success
-- dialect: duckdb
-- node_id: model.banking_app.stg_accounts
-- query_id: not available
-- desc: execute adapter call
/* {"app": "dbt", "dbt_version": "2.0.0", "node_id": "model.banking_app.stg_accounts", "profile_name": "banking_app", "target_name": "dev"} */

  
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
;

-- created_at: 2026-12-01T19:04:21.385222505+00:00
-- finished_at: 2026-12-01T19:04:21.426308172+00:00
-- elapsed: 41ms
-- outcome: success
-- dialect: duckdb
-- node_id: model.banking_app.stg_accountactivity
-- query_id: not available
-- desc: execute adapter call
/* {"app": "dbt", "dbt_version": "2.0.0", "node_id": "model.banking_app.stg_accountactivity", "profile_name": "banking_app", "target_name": "dev"} */

  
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
;

-- created_at: 2026-12-01T19:04:21.372475297+00:00
-- finished_at: 2026-12-01T19:04:21.427717588+00:00
-- elapsed: 55ms
-- outcome: success
-- dialect: duckdb
-- node_id: model.banking_app.stg_transactions
-- query_id: not available
-- desc: execute adapter call
/* {"app": "dbt", "dbt_version": "2.0.0", "node_id": "model.banking_app.stg_transactions", "profile_name": "banking_app", "target_name": "dev"} */

  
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
;

-- created_at: 2026-12-01T19:04:21.426207672+00:00
-- finished_at: 2026-12-01T19:04:21.428794172+00:00
-- elapsed: 2ms
-- outcome: success
-- dialect: duckdb
-- node_id: model.banking_app.stg_accounts
-- query_id: not available
-- desc: execute adapter call
/* {"app": "dbt", "dbt_version": "2.0.0", "node_id": "model.banking_app.stg_accounts", "profile_name": "banking_app", "target_name": "dev"} */
alter view "warehouse"."main"."stg_accounts" rename to "stg_accounts__dbt_backup";

-- created_at: 2026-12-01T19:04:21.424837463+00:00
-- finished_at: 2026-12-01T19:04:21.429041297+00:00
-- elapsed: 4ms
-- outcome: success
-- dialect: duckdb
-- node_id: model.banking_app.stg_accountholders
-- query_id: not available
-- desc: execute adapter call
/* {"app": "dbt", "dbt_version": "2.0.0", "node_id": "model.banking_app.stg_accountholders", "profile_name": "banking_app", "target_name": "dev"} */
alter view "warehouse"."main"."stg_accountholders__dbt_tmp" rename to "stg_accountholders";

-- created_at: 2026-12-01T19:04:21.428227672+00:00
-- finished_at: 2026-12-01T19:04:21.430612005+00:00
-- elapsed: 2ms
-- outcome: success
-- dialect: duckdb
-- node_id: model.banking_app.stg_transactions
-- query_id: not available
-- desc: execute adapter call
/* {"app": "dbt", "dbt_version": "2.0.0", "node_id": "model.banking_app.stg_transactions", "profile_name": "banking_app", "target_name": "dev"} */
alter view "warehouse"."main"."stg_transactions" rename to "stg_transactions__dbt_backup";

-- created_at: 2026-12-01T19:04:21.426941672+00:00
-- finished_at: 2026-12-01T19:04:21.431321005+00:00
-- elapsed: 4ms
-- outcome: success
-- dialect: duckdb
-- node_id: model.banking_app.stg_accountactivity
-- query_id: not available
-- desc: execute adapter call
/* {"app": "dbt", "dbt_version": "2.0.0", "node_id": "model.banking_app.stg_accountactivity", "profile_name": "banking_app", "target_name": "dev"} */
alter view "warehouse"."main"."stg_accountactivity" rename to "stg_accountactivity__dbt_backup";

-- created_at: 2026-12-01T19:04:21.431089588+00:00
-- finished_at: 2026-12-01T19:04:21.433060672+00:00
-- elapsed: 1ms
-- outcome: success
-- dialect: duckdb
-- node_id: model.banking_app.stg_transactions
-- query_id: not available
-- desc: execute adapter call
/* {"app": "dbt", "dbt_version": "2.0.0", "node_id": "model.banking_app.stg_transactions", "profile_name": "banking_app", "target_name": "dev"} */
alter view "warehouse"."main"."stg_transactions__dbt_tmp" rename to "stg_transactions";

-- created_at: 2026-12-01T19:04:21.431271672+00:00
-- finished_at: 2026-12-01T19:04:21.433300463+00:00
-- elapsed: 2ms
-- outcome: success
-- dialect: duckdb
-- node_id: model.banking_app.stg_accountholders
-- query_id: not available
-- desc: execute adapter call
/* {"app": "dbt", "dbt_version": "2.0.0", "node_id": "model.banking_app.stg_accountholders", "profile_name": "banking_app", "target_name": "dev"} */

      drop view if exists "warehouse"."main"."stg_accountholders__dbt_backup" cascade
    ;

-- created_at: 2026-12-01T19:04:21.429261297+00:00
-- finished_at: 2026-12-01T19:04:21.434076380+00:00
-- elapsed: 4ms
-- outcome: success
-- dialect: duckdb
-- node_id: model.banking_app.stg_accounts
-- query_id: not available
-- desc: execute adapter call
/* {"app": "dbt", "dbt_version": "2.0.0", "node_id": "model.banking_app.stg_accounts", "profile_name": "banking_app", "target_name": "dev"} */
alter view "warehouse"."main"."stg_accounts__dbt_tmp" rename to "stg_accounts";

-- created_at: 2026-12-01T19:04:21.431975547+00:00
-- finished_at: 2026-12-01T19:04:21.435962297+00:00
-- elapsed: 3ms
-- outcome: success
-- dialect: duckdb
-- node_id: model.banking_app.stg_accountactivity
-- query_id: not available
-- desc: execute adapter call
/* {"app": "dbt", "dbt_version": "2.0.0", "node_id": "model.banking_app.stg_accountactivity", "profile_name": "banking_app", "target_name": "dev"} */
alter view "warehouse"."main"."stg_accountactivity__dbt_tmp" rename to "stg_accountactivity";

-- created_at: 2026-12-01T19:04:21.434848255+00:00
-- finished_at: 2026-12-01T19:04:21.436494422+00:00
-- elapsed: 1ms
-- outcome: success
-- dialect: duckdb
-- node_id: model.banking_app.stg_accounts
-- query_id: not available
-- desc: execute adapter call
/* {"app": "dbt", "dbt_version": "2.0.0", "node_id": "model.banking_app.stg_accounts", "profile_name": "banking_app", "target_name": "dev"} */

      drop view if exists "warehouse"."main"."stg_accounts__dbt_backup" cascade
    ;

-- created_at: 2026-12-01T19:04:21.433926797+00:00
-- finished_at: 2026-12-01T19:04:21.437205297+00:00
-- elapsed: 3ms
-- outcome: success
-- dialect: duckdb
-- node_id: model.banking_app.stg_transactions
-- query_id: not available
-- desc: execute adapter call
/* {"app": "dbt", "dbt_version": "2.0.0", "node_id": "model.banking_app.stg_transactions", "profile_name": "banking_app", "target_name": "dev"} */

      drop view if exists "warehouse"."main"."stg_transactions__dbt_backup" cascade
    ;

-- created_at: 2026-12-01T19:04:21.436700588+00:00
-- finished_at: 2026-12-01T19:04:21.438265088+00:00
-- elapsed: 1ms
-- outcome: success
-- dialect: duckdb
-- node_id: model.banking_app.stg_accountactivity
-- query_id: not available
-- desc: execute adapter call
/* {"app": "dbt", "dbt_version": "2.0.0", "node_id": "model.banking_app.stg_accountactivity", "profile_name": "banking_app", "target_name": "dev"} */

      drop view if exists "warehouse"."main"."stg_accountactivity__dbt_backup" cascade
    ;

-- created_at: 2026-12-01T19:04:21.441515588+00:00
-- finished_at: 2026-12-01T19:04:21.461242005+00:00
-- elapsed: 19ms
-- outcome: success
-- dialect: duckdb
-- node_id: model.banking_app.dim_date
-- query_id: not available
-- desc: execute adapter call
/* {"app": "dbt", "dbt_version": "2.0.0", "node_id": "model.banking_app.dim_date", "profile_name": "banking_app", "target_name": "dev"} */

  
    
    
    create  table
      "warehouse"."main_gold"."dim_date__dbt_tmp"
  
    as (
      

-- One row per calendar day, for grouping and filtering facts by day, week,
-- month or year without every query repeating the date arithmetic. Facts join
-- on their date columns: fct_ledger_entries.entry_date, fct_login_events.event_date.
--
-- Runs from dim_date_start to a year past today, and is rebuilt in full each
-- run (about a thousand rows), so the end date keeps moving forward on its own.
-- Pass an earlier start if you load older data:
--     dbt run --vars '{dim_date_start: 2020-01-01}'

with days as (
    select cast(range as date) as date_day
    from range(
        date '2025-01-01',
        current_date + interval 366 day,
        interval 1 day
    )
)

select date_day
    , year(date_day) as year
    , quarter(date_day) as quarter
    , month(date_day) as month
    , monthname(date_day) as month_name
    , strftime(date_day, '%Y-%m') as year_month
    , cast(date_trunc('month', date_day) as date) as month_start
    -- ISO weeks start on Monday. Days at the turn of the year can belong to the
    -- previous or next year's weeks (2025-12-29 is week 1 of 2026), so group
    -- weeks by iso_year and iso_week, never by year and iso_week.
    , cast(date_trunc('week', date_day) as date) as week_start
    , isoyear(date_day) as iso_year
    , week(date_day) as iso_week
    , day(date_day) as day_of_month
    , dayofyear(date_day) as day_of_year
    -- 1 = Monday ... 7 = Sunday
    , isodow(date_day) as day_of_week
    , dayname(date_day) as day_name
    , isodow(date_day) in (6, 7) as is_weekend
    , date_day = last_day(date_day) as is_month_end
from days
    );
  
    
  ;

-- created_at: 2026-12-01T19:04:21.462219172+00:00
-- finished_at: 2026-12-01T19:04:21.463329463+00:00
-- elapsed: 1ms
-- outcome: success
-- dialect: duckdb
-- node_id: model.banking_app.dim_date
-- query_id: not available
-- desc: execute adapter call
/* {"app": "dbt", "dbt_version": "2.0.0", "node_id": "model.banking_app.dim_date", "profile_name": "banking_app", "target_name": "dev"} */

    SELECT index_name
    FROM duckdb_indexes()
    WHERE schema_name = 'main_gold'
      AND table_name = 'dim_date'
  ;

-- created_at: 2026-12-01T19:04:21.464730505+00:00
-- finished_at: 2026-12-01T19:04:21.466239213+00:00
-- elapsed: 1ms
-- outcome: success
-- dialect: duckdb
-- node_id: model.banking_app.dim_date
-- query_id: not available
-- desc: execute adapter call
/* {"app": "dbt", "dbt_version": "2.0.0", "node_id": "model.banking_app.dim_date", "profile_name": "banking_app", "target_name": "dev"} */

    SELECT COUNT(*) as remaining_indexes
    FROM duckdb_indexes()
    WHERE schema_name = 'main_gold'
      AND table_name = 'dim_date'
  ;

-- created_at: 2026-12-01T19:04:21.439868088+00:00
-- finished_at: 2026-12-01T19:04:21.472132047+00:00
-- elapsed: 32ms
-- outcome: success
-- dialect: duckdb
-- node_id: model.banking_app.stg_ledger
-- query_id: not available
-- desc: execute adapter call
/* {"app": "dbt", "dbt_version": "2.0.0", "node_id": "model.banking_app.stg_ledger", "profile_name": "banking_app", "target_name": "dev"} */

  
  create view "warehouse"."main"."stg_ledger__dbt_tmp" as (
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
from read_parquet('s3://bronze/topics/transactions.public.ledger_entries/event_date=*/*.parquet', hive_partitioning=true, union_by_name=true)
  );
;

-- created_at: 2026-12-01T19:04:21.467213255+00:00
-- finished_at: 2026-12-01T19:04:21.474779047+00:00
-- elapsed: 7ms
-- outcome: success
-- dialect: duckdb
-- node_id: model.banking_app.dim_date
-- query_id: not available
-- desc: execute adapter call
/* {"app": "dbt", "dbt_version": "2.0.0", "node_id": "model.banking_app.dim_date", "profile_name": "banking_app", "target_name": "dev"} */
alter table "warehouse"."main_gold"."dim_date" rename to "dim_date__dbt_backup";

-- created_at: 2026-12-01T19:04:21.440180255+00:00
-- finished_at: 2026-12-01T19:04:21.493755630+00:00
-- elapsed: 53ms
-- outcome: success
-- dialect: duckdb
-- node_id: model.banking_app.stg_users
-- query_id: not available
-- desc: execute adapter call
/* {"app": "dbt", "dbt_version": "2.0.0", "node_id": "model.banking_app.stg_users", "profile_name": "banking_app", "target_name": "dev"} */

  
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
;

-- created_at: 2026-12-01T19:04:21.473252505+00:00
-- finished_at: 2026-12-01T19:04:21.524174047+00:00
-- elapsed: 50ms
-- outcome: success
-- dialect: duckdb
-- node_id: model.banking_app.stg_ledger
-- query_id: not available
-- desc: execute adapter call
/* {"app": "dbt", "dbt_version": "2.0.0", "node_id": "model.banking_app.stg_ledger", "profile_name": "banking_app", "target_name": "dev"} */
alter view "warehouse"."main"."stg_ledger" rename to "stg_ledger__dbt_backup";

-- created_at: 2026-12-01T19:04:21.469428922+00:00
-- finished_at: 2026-12-01T19:04:21.524240088+00:00
-- elapsed: 54ms
-- outcome: success
-- dialect: duckdb
-- node_id: model.banking_app.account_holders
-- query_id: not available
-- desc: execute adapter call
/* {"app": "dbt", "dbt_version": "2.0.0", "node_id": "model.banking_app.account_holders", "profile_name": "banking_app", "target_name": "dev"} */

    
      select
          column_name,
          data_type,
          character_maximum_length,
          numeric_precision,
          numeric_scale

      from system.information_schema.columns
      where table_name = 'account_holders'
      
      and lower(table_schema) = 'main_silver'
      
      
      and lower(table_catalog) = 'warehouse'
      
      order by ordinal_position

    
  ;

-- created_at: 2026-12-01T19:04:21.476817088+00:00
-- finished_at: 2026-12-01T19:04:21.539551547+00:00
-- elapsed: 62ms
-- outcome: success
-- dialect: duckdb
-- node_id: model.banking_app.dim_date
-- query_id: not available
-- desc: execute adapter call
/* {"app": "dbt", "dbt_version": "2.0.0", "node_id": "model.banking_app.dim_date", "profile_name": "banking_app", "target_name": "dev"} */
alter table "warehouse"."main_gold"."dim_date__dbt_tmp" rename to "dim_date";

-- created_at: 2026-12-01T19:04:21.495141880+00:00
-- finished_at: 2026-12-01T19:04:21.540323880+00:00
-- elapsed: 45ms
-- outcome: success
-- dialect: duckdb
-- node_id: model.banking_app.stg_users
-- query_id: not available
-- desc: execute adapter call
/* {"app": "dbt", "dbt_version": "2.0.0", "node_id": "model.banking_app.stg_users", "profile_name": "banking_app", "target_name": "dev"} */
alter view "warehouse"."main"."stg_users" rename to "stg_users__dbt_backup";

-- created_at: 2026-12-01T19:04:21.525870880+00:00
-- finished_at: 2026-12-01T19:04:21.541676588+00:00
-- elapsed: 15ms
-- outcome: success
-- dialect: duckdb
-- node_id: model.banking_app.stg_ledger
-- query_id: not available
-- desc: execute adapter call
/* {"app": "dbt", "dbt_version": "2.0.0", "node_id": "model.banking_app.stg_ledger", "profile_name": "banking_app", "target_name": "dev"} */
alter view "warehouse"."main"."stg_ledger__dbt_tmp" rename to "stg_ledger";

-- created_at: 2026-12-01T19:04:21.540776922+00:00
-- finished_at: 2026-12-01T19:04:21.542991672+00:00
-- elapsed: 2ms
-- outcome: success
-- dialect: duckdb
-- node_id: model.banking_app.dim_date
-- query_id: not available
-- desc: execute adapter call
/* {"app": "dbt", "dbt_version": "2.0.0", "node_id": "model.banking_app.dim_date", "profile_name": "banking_app", "target_name": "dev"} */

      drop table if exists "warehouse"."main_gold"."dim_date__dbt_backup" cascade
    ;

-- created_at: 2026-12-01T19:04:21.540980880+00:00
-- finished_at: 2026-12-01T19:04:21.544229797+00:00
-- elapsed: 3ms
-- outcome: success
-- dialect: duckdb
-- node_id: model.banking_app.stg_users
-- query_id: not available
-- desc: execute adapter call
/* {"app": "dbt", "dbt_version": "2.0.0", "node_id": "model.banking_app.stg_users", "profile_name": "banking_app", "target_name": "dev"} */
alter view "warehouse"."main"."stg_users__dbt_tmp" rename to "stg_users";

-- created_at: 2026-12-01T19:04:21.542620838+00:00
-- finished_at: 2026-12-01T19:04:21.545522422+00:00
-- elapsed: 2ms
-- outcome: success
-- dialect: duckdb
-- node_id: model.banking_app.stg_ledger
-- query_id: not available
-- desc: execute adapter call
/* {"app": "dbt", "dbt_version": "2.0.0", "node_id": "model.banking_app.stg_ledger", "profile_name": "banking_app", "target_name": "dev"} */

      drop view if exists "warehouse"."main"."stg_ledger__dbt_backup" cascade
    ;

-- created_at: 2026-12-01T19:04:21.545538547+00:00
-- finished_at: 2026-12-01T19:04:21.549438672+00:00
-- elapsed: 3ms
-- outcome: success
-- dialect: duckdb
-- node_id: model.banking_app.stg_users
-- query_id: not available
-- desc: execute adapter call
/* {"app": "dbt", "dbt_version": "2.0.0", "node_id": "model.banking_app.stg_users", "profile_name": "banking_app", "target_name": "dev"} */

      drop view if exists "warehouse"."main"."stg_users__dbt_backup" cascade
    ;

-- created_at: 2026-12-01T19:04:21.547860547+00:00
-- finished_at: 2026-12-01T19:04:21.553429797+00:00
-- elapsed: 5ms
-- outcome: success
-- dialect: duckdb
-- node_id: model.banking_app.transactions
-- query_id: not available
-- desc: execute adapter call
/* {"app": "dbt", "dbt_version": "2.0.0", "node_id": "model.banking_app.transactions", "profile_name": "banking_app", "target_name": "dev"} */

    
      select
          column_name,
          data_type,
          character_maximum_length,
          numeric_precision,
          numeric_scale

      from system.information_schema.columns
      where table_name = 'transactions'
      
      and lower(table_schema) = 'main_silver'
      
      
      and lower(table_catalog) = 'warehouse'
      
      order by ordinal_position

    
  ;

-- created_at: 2026-12-01T19:04:21.546036880+00:00
-- finished_at: 2026-12-01T19:04:21.553993255+00:00
-- elapsed: 7ms
-- outcome: success
-- dialect: duckdb
-- node_id: model.banking_app.user_accountactivity
-- query_id: not available
-- desc: execute adapter call
/* {"app": "dbt", "dbt_version": "2.0.0", "node_id": "model.banking_app.user_accountactivity", "profile_name": "banking_app", "target_name": "dev"} */

    
      select
          column_name,
          data_type,
          character_maximum_length,
          numeric_precision,
          numeric_scale

      from system.information_schema.columns
      where table_name = 'user_accountactivity'
      
      and lower(table_schema) = 'main_silver'
      
      
      and lower(table_catalog) = 'warehouse'
      
      order by ordinal_position

    
  ;

-- created_at: 2026-12-01T19:04:21.555869713+00:00
-- finished_at: 2026-12-01T19:04:21.557692797+00:00
-- elapsed: 1ms
-- outcome: success
-- dialect: duckdb
-- node_id: model.banking_app.accounts
-- query_id: not available
-- desc: execute adapter call
/* {"app": "dbt", "dbt_version": "2.0.0", "node_id": "model.banking_app.accounts", "profile_name": "banking_app", "target_name": "dev"} */

    
      select
          column_name,
          data_type,
          character_maximum_length,
          numeric_precision,
          numeric_scale

      from system.information_schema.columns
      where table_name = 'accounts'
      
      and lower(table_schema) = 'main_silver'
      
      
      and lower(table_catalog) = 'warehouse'
      
      order by ordinal_position

    
  ;

-- created_at: 2026-12-01T19:04:21.531892547+00:00
-- finished_at: 2026-12-01T19:04:21.571375713+00:00
-- elapsed: 39ms
-- outcome: success
-- dialect: duckdb
-- node_id: model.banking_app.account_holders
-- query_id: not available
-- desc: execute adapter call
/* {"app": "dbt", "dbt_version": "2.0.0", "node_id": "model.banking_app.account_holders", "profile_name": "banking_app", "target_name": "dev"} */

  
    
    
    create temporary table
      "account_holders__dbt_tmp_ad37bca8_c444_4e8c_8fef_2104aadce98c"
  
    as (
      

-- Current state of each user-account link. Same incremental pattern as
-- silver/transactions.sql, keyed on the composite primary key (user_id, account_id).
select user_id
    , account_id
    , relationship
    , created_at
    , updated_at
    , is_deleted
    , lsn
    -- when a run last merged this row; gold models use it to pick up only rows
    -- that changed since their own last build
    , cast('2026-12-01 19:04:15' as timestamp) as loaded_at
from "warehouse"."main"."stg_accountholders"

where event_date >= date '2026-11-30'

qualify row_number() over (partition by user_id, account_id order by lsn desc) = 1
    );
  
    
  ;


    MERGE INTO "warehouse"."main_silver"."account_holders" AS DBT_INTERNAL_DEST
        USING "account_holders__dbt_tmp_ad37bca8_c444_4e8c_8fef_2104aadce98c" AS DBT_INTERNAL_SOURCE
        
            
                
                    
                
                    
                
            
        
        ON (DBT_INTERNAL_SOURCE.user_id = DBT_INTERNAL_DEST.user_id) AND (DBT_INTERNAL_SOURCE.account_id = DBT_INTERNAL_DEST.account_id)
    
    WHEN MATCHED
    THEN
        UPDATE BY NAME
    WHEN NOT MATCHED
        
    THEN
        INSERT BY NAME

  ;

-- created_at: 2026-12-01T19:04:21.574133088+00:00
-- finished_at: 2026-12-01T19:04:21.574784463+00:00
-- elapsed: 651us
-- outcome: success
-- dialect: duckdb
-- node_id: model.banking_app.account_holders
-- query_id: not available
-- desc: execute adapter call
/* {"app": "dbt", "dbt_version": "2.0.0", "node_id": "model.banking_app.account_holders", "profile_name": "banking_app", "target_name": "dev"} */

        delete from "warehouse"."main_silver"."account_holders" where is_deleted = 1
      ;

-- created_at: 2026-12-01T19:04:21.560391338+00:00
-- finished_at: 2026-12-01T19:04:21.582325422+00:00
-- elapsed: 21ms
-- outcome: success
-- dialect: duckdb
-- node_id: model.banking_app.accounts
-- query_id: not available
-- desc: execute adapter call
/* {"app": "dbt", "dbt_version": "2.0.0", "node_id": "model.banking_app.accounts", "profile_name": "banking_app", "target_name": "dev"} */

  
    
    
    create temporary table
      "accounts__dbt_tmp_87ecaf1c_4af5_4db1_8f1d_71da1239f453"
  
    as (
      

-- Current state of each account. Same incremental pattern as silver/transactions.sql:
-- read bronze folders from run_date() onwards, keep each account's newest change,
-- merge it in, and let the post-hook remove deleted accounts.
select cast(id as uuid) as id
    , cast(balance as numeric(38, 2)) as balance
    , status
    , account_type
    -- The internal clearing account legitimately runs a negative balance, so
    -- totals over customer balances need to leave it out.
    , account_type = 'internal' as is_internal
    , cast(created_at as timestamp) as created_at
    , cast(updated_at as timestamp) as updated_at
    , iban
    , is_deleted
    , lsn
    -- when a run last merged this row; gold models use it to pick up only rows
    -- that changed since their own last build
    , cast('2026-12-01 19:04:15' as timestamp) as loaded_at
from "warehouse"."main"."stg_accounts"

where event_date >= date '2026-11-30'

qualify row_number() over (partition by id order by lsn desc) = 1
    );
  
    
  ;


    MERGE INTO "warehouse"."main_silver"."accounts" AS DBT_INTERNAL_DEST
        USING "accounts__dbt_tmp_87ecaf1c_4af5_4db1_8f1d_71da1239f453" AS DBT_INTERNAL_SOURCE
        
            
                
            
        
        ON (DBT_INTERNAL_SOURCE.id = DBT_INTERNAL_DEST.id)
    
    WHEN MATCHED
    THEN
        UPDATE BY NAME
    WHEN NOT MATCHED
        
    THEN
        INSERT BY NAME

  ;

-- created_at: 2026-12-01T19:04:21.556203213+00:00
-- finished_at: 2026-12-01T19:04:21.585892380+00:00
-- elapsed: 29ms
-- outcome: success
-- dialect: duckdb
-- node_id: model.banking_app.transactions
-- query_id: not available
-- desc: execute adapter call
/* {"app": "dbt", "dbt_version": "2.0.0", "node_id": "model.banking_app.transactions", "profile_name": "banking_app", "target_name": "dev"} */

  
    
    
    create temporary table
      "transactions__dbt_tmp_d26e1904_ac72_4a98_90aa_f99c7d39a560"
  
    as (
      

-- Current state of each transaction.
--
-- First run: every event in bronze. Daily runs: only events in bronze folders
-- from run_date() onwards (yesterday by default), so DuckDB skips the older
-- folders. The filter has to come before the qualify for that to work.
--
-- Each transaction's newest change among those events is merged in. If that
-- change is a delete, the post-hook removes the row, so is_deleted is always 0
-- once a run finishes; it is only kept for the hook to read.
select id
    , idempotency_key
    , cast(initiated_by as uuid) as initiated_by
    , cast(account_id as uuid) as account_id
    , txn_type
    , status
    , cast(amount as numeric(38, 2)) as amount
    , currency
    , destination_account_iban
    , description
    , failure_reason
    , cast(reverse_transaction_id as uuid) as reverse_transaction_id
    , cast(created_at as timestamp) as created_at
    , cast(updated_at as timestamp) as updated_at
    , cast(completed_at as timestamp) as completed_at
    , is_deleted
    -- the commit position of the change applied, for tracing a row back to bronze
    , lsn
    -- when a run last merged this row; gold models use it to pick up only rows
    -- that changed since their own last build
    , cast('2026-12-01 19:04:15' as timestamp) as loaded_at
from "warehouse"."main"."stg_transactions"

where event_date >= date '2026-11-30'

qualify row_number() over (partition by id order by lsn desc) = 1
    );
  
    
  ;


    MERGE INTO "warehouse"."main_silver"."transactions" AS DBT_INTERNAL_DEST
        USING "transactions__dbt_tmp_d26e1904_ac72_4a98_90aa_f99c7d39a560" AS DBT_INTERNAL_SOURCE
        
            
                
            
        
        ON (DBT_INTERNAL_SOURCE.id = DBT_INTERNAL_DEST.id)
    
    WHEN MATCHED
    THEN
        UPDATE BY NAME
    WHEN NOT MATCHED
        
    THEN
        INSERT BY NAME

  ;

-- created_at: 2026-12-01T19:04:21.584042422+00:00
-- finished_at: 2026-12-01T19:04:21.586316672+00:00
-- elapsed: 2ms
-- outcome: success
-- dialect: duckdb
-- node_id: model.banking_app.accounts
-- query_id: not available
-- desc: execute adapter call
/* {"app": "dbt", "dbt_version": "2.0.0", "node_id": "model.banking_app.accounts", "profile_name": "banking_app", "target_name": "dev"} */

        delete from "warehouse"."main_silver"."accounts" where is_deleted = 1
      ;

-- created_at: 2026-12-01T19:04:21.587072422+00:00
-- finished_at: 2026-12-01T19:04:21.587954547+00:00
-- elapsed: 882us
-- outcome: success
-- dialect: duckdb
-- node_id: model.banking_app.transactions
-- query_id: not available
-- desc: execute adapter call
/* {"app": "dbt", "dbt_version": "2.0.0", "node_id": "model.banking_app.transactions", "profile_name": "banking_app", "target_name": "dev"} */

        delete from "warehouse"."main_silver"."transactions" where is_deleted = 1
      ;

-- created_at: 2026-12-01T19:04:21.592701505+00:00
-- finished_at: 2026-12-01T19:04:21.594372005+00:00
-- elapsed: 1ms
-- outcome: success
-- dialect: duckdb
-- node_id: model.banking_app.ledger_entries
-- query_id: not available
-- desc: execute adapter call
/* {"app": "dbt", "dbt_version": "2.0.0", "node_id": "model.banking_app.ledger_entries", "profile_name": "banking_app", "target_name": "dev"} */

    
      select
          column_name,
          data_type,
          character_maximum_length,
          numeric_precision,
          numeric_scale

      from system.information_schema.columns
      where table_name = 'ledger_entries'
      
      and lower(table_schema) = 'main_silver'
      
      
      and lower(table_catalog) = 'warehouse'
      
      order by ordinal_position

    
  ;

-- created_at: 2026-12-01T19:04:21.592705630+00:00
-- finished_at: 2026-12-01T19:04:21.594409880+00:00
-- elapsed: 1ms
-- outcome: success
-- dialect: duckdb
-- node_id: model.banking_app.users
-- query_id: not available
-- desc: execute adapter call
/* {"app": "dbt", "dbt_version": "2.0.0", "node_id": "model.banking_app.users", "profile_name": "banking_app", "target_name": "dev"} */

    
      select
          column_name,
          data_type,
          character_maximum_length,
          numeric_precision,
          numeric_scale

      from system.information_schema.columns
      where table_name = 'users'
      
      and lower(table_schema) = 'main_silver'
      
      
      and lower(table_catalog) = 'warehouse'
      
      order by ordinal_position

    
  ;

-- created_at: 2026-12-01T19:04:21.557410672+00:00
-- finished_at: 2026-12-01T19:04:21.618238547+00:00
-- elapsed: 60ms
-- outcome: success
-- dialect: duckdb
-- node_id: model.banking_app.user_accountactivity
-- query_id: not available
-- desc: execute adapter call
/* {"app": "dbt", "dbt_version": "2.0.0", "node_id": "model.banking_app.user_accountactivity", "profile_name": "banking_app", "target_name": "dev"} */

  
    
    
    create temporary table
      "user_accountactivity__dbt_tmp_8d7e8f9e_efb9_4c88_a928_2c84b5405303"
  
    as (
      

-- Login and logout activity. Append-only like the ledger, so the dedup only
-- guards against the same row arriving twice. Same incremental pattern as
-- silver/transactions.sql.
select id
    , initiated_by
    , activity
    , activity_outcome
    , outcome_reason
    , created_at
    , is_deleted
    , lsn
    -- when a run last merged this row; gold models use it to pick up only rows
    -- that changed since their own last build
    , cast('2026-12-01 19:04:15' as timestamp) as loaded_at
from "warehouse"."main"."stg_accountactivity"

where event_date >= date '2026-11-30'

qualify row_number() over (partition by id order by lsn desc) = 1
    );
  
    
  ;


    MERGE INTO "warehouse"."main_silver"."user_accountactivity" AS DBT_INTERNAL_DEST
        USING "user_accountactivity__dbt_tmp_8d7e8f9e_efb9_4c88_a928_2c84b5405303" AS DBT_INTERNAL_SOURCE
        
            
                
            
        
        ON (DBT_INTERNAL_SOURCE.id = DBT_INTERNAL_DEST.id)
    
    WHEN MATCHED
    THEN
        UPDATE BY NAME
    WHEN NOT MATCHED
        
    THEN
        INSERT BY NAME

  ;

-- created_at: 2026-12-01T19:04:21.608986047+00:00
-- finished_at: 2026-12-01T19:04:21.620887880+00:00
-- elapsed: 11ms
-- outcome: success
-- dialect: duckdb
-- node_id: model.banking_app.bridge_account_holders
-- query_id: not available
-- desc: execute adapter call
/* {"app": "dbt", "dbt_version": "2.0.0", "node_id": "model.banking_app.bridge_account_holders", "profile_name": "banking_app", "target_name": "dev"} */

  
    
    
    create  table
      "warehouse"."main_gold"."bridge_account_holders__dbt_tmp"
  
    as (
      

-- One row per user-account link: the many-to-many between dim_users and
-- dim_accounts.
--
-- Rebuilt in full on every run rather than incrementally, because each row's
-- ownership_share depends on the other holders of the same account: adding or
-- removing one holder changes the share on every other row of that account,
-- and an incremental merge would only rewrite the row that changed.
--
-- Joining a fact through this bridge repeats each account's rows once per
-- holder, so totals by user double count joint accounts. Either multiply amounts
-- by ownership_share, or filter on relationship when the question is about
-- access rather than money ("who can see this account").

with holders as (
    select cast(account_id as uuid) as account_id
        , cast(user_id as uuid) as user_id
        , relationship
        -- primary and joint holders own the money; a beneficiary doesn't
        , relationship in ('primary', 'joint') as is_owner
        , created_at
    from "warehouse"."main_silver"."account_holders"
)

select account_id
    , user_id
    , relationship
    , is_owner
    -- Each owner's share of the account: 1 for a sole owner, 0.5 each on a joint
    -- account, 0 for a beneficiary. Owners' shares add up to 1 per account, so
    -- amounts allocated with it add back up to the account total.
    , case
        when is_owner then 1.0 / count(*) filter (where is_owner) over (partition by account_id)
        else 0
      end as ownership_share
    , created_at as holder_since
from holders
    );
  
    
  ;

-- created_at: 2026-12-01T19:04:21.620102589+00:00
-- finished_at: 2026-12-01T19:04:21.621607422+00:00
-- elapsed: 1ms
-- outcome: success
-- dialect: duckdb
-- node_id: model.banking_app.user_accountactivity
-- query_id: not available
-- desc: execute adapter call
/* {"app": "dbt", "dbt_version": "2.0.0", "node_id": "model.banking_app.user_accountactivity", "profile_name": "banking_app", "target_name": "dev"} */

        delete from "warehouse"."main_silver"."user_accountactivity" where is_deleted = 1
      ;

-- created_at: 2026-12-01T19:04:21.621470255+00:00
-- finished_at: 2026-12-01T19:04:21.621799672+00:00
-- elapsed: 329us
-- outcome: success
-- dialect: duckdb
-- node_id: model.banking_app.bridge_account_holders
-- query_id: not available
-- desc: execute adapter call
/* {"app": "dbt", "dbt_version": "2.0.0", "node_id": "model.banking_app.bridge_account_holders", "profile_name": "banking_app", "target_name": "dev"} */

    SELECT index_name
    FROM duckdb_indexes()
    WHERE schema_name = 'main_gold'
      AND table_name = 'bridge_account_holders'
  ;

-- created_at: 2026-12-01T19:04:21.622280505+00:00
-- finished_at: 2026-12-01T19:04:21.623115047+00:00
-- elapsed: 834us
-- outcome: success
-- dialect: duckdb
-- node_id: model.banking_app.bridge_account_holders
-- query_id: not available
-- desc: execute adapter call
/* {"app": "dbt", "dbt_version": "2.0.0", "node_id": "model.banking_app.bridge_account_holders", "profile_name": "banking_app", "target_name": "dev"} */

    SELECT COUNT(*) as remaining_indexes
    FROM duckdb_indexes()
    WHERE schema_name = 'main_gold'
      AND table_name = 'bridge_account_holders'
  ;

-- created_at: 2026-12-01T19:04:21.633086714+00:00
-- finished_at: 2026-12-01T19:04:21.636232964+00:00
-- elapsed: 3ms
-- outcome: success
-- dialect: duckdb
-- node_id: model.banking_app.fct_transactions
-- query_id: not available
-- desc: execute adapter call
/* {"app": "dbt", "dbt_version": "2.0.0", "node_id": "model.banking_app.fct_transactions", "profile_name": "banking_app", "target_name": "dev"} */

    
      select
          column_name,
          data_type,
          character_maximum_length,
          numeric_precision,
          numeric_scale

      from system.information_schema.columns
      where table_name = 'fct_transactions'
      
      and lower(table_schema) = 'main_gold'
      
      
      and lower(table_catalog) = 'warehouse'
      
      order by ordinal_position

    
  ;

-- created_at: 2026-12-01T19:04:21.597567005+00:00
-- finished_at: 2026-12-01T19:04:21.648741839+00:00
-- elapsed: 51ms
-- outcome: success
-- dialect: duckdb
-- node_id: model.banking_app.ledger_entries
-- query_id: not available
-- desc: execute adapter call
/* {"app": "dbt", "dbt_version": "2.0.0", "node_id": "model.banking_app.ledger_entries", "profile_name": "banking_app", "target_name": "dev"} */

  
    
    
    create temporary table
      "ledger_entries__dbt_tmp_300e3a13_e7b7_4f34_9de6_768296922d1e"
  
    as (
      

-- Ledger entries. The table is append-only, so the dedup normally has nothing to
-- collapse, but it still guards against the same row arriving twice, for example
-- when Debezium re-snapshots the table. Same incremental pattern as
-- silver/transactions.sql.
select cast(id as bigint) as id
    , cast(transaction_id as uuid) as transaction_id
    , account_iban
    , direction
    , cast(amount as numeric(38, 2)) as amount
    , cast(balance_after as numeric(38, 2)) as balance_after
    , cast(created_at as timestamp) as created_at
    , is_deleted
    , lsn
    -- when a run last merged this row; gold models use it to pick up only rows
    -- that changed since their own last build
    , cast('2026-12-01 19:04:15' as timestamp) as loaded_at
from "warehouse"."main"."stg_ledger"

where event_date >= date '2026-11-30'

qualify row_number() over (partition by id order by lsn desc) = 1
    );
  
    
  ;


    MERGE INTO "warehouse"."main_silver"."ledger_entries" AS DBT_INTERNAL_DEST
        USING "ledger_entries__dbt_tmp_300e3a13_e7b7_4f34_9de6_768296922d1e" AS DBT_INTERNAL_SOURCE
        
            
                
            
        
        ON (DBT_INTERNAL_SOURCE.id = DBT_INTERNAL_DEST.id)
    
    WHEN MATCHED
    THEN
        UPDATE BY NAME
    WHEN NOT MATCHED
        
    THEN
        INSERT BY NAME

  ;

-- created_at: 2026-12-01T19:04:21.624024089+00:00
-- finished_at: 2026-12-01T19:04:21.649267714+00:00
-- elapsed: 25ms
-- outcome: success
-- dialect: duckdb
-- node_id: model.banking_app.bridge_account_holders
-- query_id: not available
-- desc: execute adapter call
/* {"app": "dbt", "dbt_version": "2.0.0", "node_id": "model.banking_app.bridge_account_holders", "profile_name": "banking_app", "target_name": "dev"} */
alter table "warehouse"."main_gold"."bridge_account_holders" rename to "bridge_account_holders__dbt_backup";

-- created_at: 2026-12-01T19:04:21.649838255+00:00
-- finished_at: 2026-12-01T19:04:21.650478339+00:00
-- elapsed: 640us
-- outcome: success
-- dialect: duckdb
-- node_id: model.banking_app.ledger_entries
-- query_id: not available
-- desc: execute adapter call
/* {"app": "dbt", "dbt_version": "2.0.0", "node_id": "model.banking_app.ledger_entries", "profile_name": "banking_app", "target_name": "dev"} */

        delete from "warehouse"."main_silver"."ledger_entries" where is_deleted = 1
      ;

-- created_at: 2026-12-01T19:04:21.654151672+00:00
-- finished_at: 2026-12-01T19:04:21.656109839+00:00
-- elapsed: 1ms
-- outcome: success
-- dialect: duckdb
-- node_id: model.banking_app.fct_login_events
-- query_id: not available
-- desc: execute adapter call
/* {"app": "dbt", "dbt_version": "2.0.0", "node_id": "model.banking_app.fct_login_events", "profile_name": "banking_app", "target_name": "dev"} */

    
      select
          column_name,
          data_type,
          character_maximum_length,
          numeric_precision,
          numeric_scale

      from system.information_schema.columns
      where table_name = 'fct_login_events'
      
      and lower(table_schema) = 'main_gold'
      
      
      and lower(table_catalog) = 'warehouse'
      
      order by ordinal_position

    
  ;

-- created_at: 2026-12-01T19:04:21.601863297+00:00
-- finished_at: 2026-12-01T19:04:21.678233047+00:00
-- elapsed: 76ms
-- outcome: success
-- dialect: duckdb
-- node_id: model.banking_app.users
-- query_id: not available
-- desc: execute adapter call
/* {"app": "dbt", "dbt_version": "2.0.0", "node_id": "model.banking_app.users", "profile_name": "banking_app", "target_name": "dev"} */

  
    
    
    create temporary table
      "users__dbt_tmp_799d8e38_8668_4ed8_8fce_4817dbd00b12"
  
    as (
      

-- Current state of each user. Same incremental pattern as silver/transactions.sql:
-- read bronze folders from run_date() onwards, keep each user's newest change,
-- merge it in, and let the post-hook remove deleted users.
select id
    , lower(trim(email)) as email
    , phone_number
    , first_name
    , last_name
    , date_of_birth
    , address
    , status
    , cast(created_at as timestamp) as created_at
    , cast(updated_at as timestamp) as updated_at
    , is_deleted
    , lsn
    -- when a run last merged this row; gold models use it to pick up only rows
    -- that changed since their own last build
    , cast('2026-12-01 19:04:15' as timestamp) as loaded_at
from "warehouse"."main"."stg_users"

where event_date >= date '2026-11-30'

qualify row_number() over (partition by id order by lsn desc) = 1
    );
  
    
  ;


    MERGE INTO "warehouse"."main_silver"."users" AS DBT_INTERNAL_DEST
        USING "users__dbt_tmp_799d8e38_8668_4ed8_8fce_4817dbd00b12" AS DBT_INTERNAL_SOURCE
        
            
                
            
        
        ON (DBT_INTERNAL_SOURCE.id = DBT_INTERNAL_DEST.id)
    
    WHEN MATCHED
    THEN
        UPDATE BY NAME
    WHEN NOT MATCHED
        
    THEN
        INSERT BY NAME

  ;

-- created_at: 2026-12-01T19:04:21.649958630+00:00
-- finished_at: 2026-12-01T19:04:21.678573214+00:00
-- elapsed: 28ms
-- outcome: success
-- dialect: duckdb
-- node_id: model.banking_app.bridge_account_holders
-- query_id: not available
-- desc: execute adapter call
/* {"app": "dbt", "dbt_version": "2.0.0", "node_id": "model.banking_app.bridge_account_holders", "profile_name": "banking_app", "target_name": "dev"} */
alter table "warehouse"."main_gold"."bridge_account_holders__dbt_tmp" rename to "bridge_account_holders";

-- created_at: 2026-12-01T19:04:21.679064047+00:00
-- finished_at: 2026-12-01T19:04:21.679639964+00:00
-- elapsed: 575us
-- outcome: success
-- dialect: duckdb
-- node_id: model.banking_app.users
-- query_id: not available
-- desc: execute adapter call
/* {"app": "dbt", "dbt_version": "2.0.0", "node_id": "model.banking_app.users", "profile_name": "banking_app", "target_name": "dev"} */

        delete from "warehouse"."main_silver"."users" where is_deleted = 1
      ;

-- created_at: 2026-12-01T19:04:21.638931172+00:00
-- finished_at: 2026-12-01T19:04:21.771408214+00:00
-- elapsed: 132ms
-- outcome: success
-- dialect: duckdb
-- node_id: model.banking_app.fct_transactions
-- query_id: not available
-- desc: execute adapter call
/* {"app": "dbt", "dbt_version": "2.0.0", "node_id": "model.banking_app.fct_transactions", "profile_name": "banking_app", "target_name": "dev"} */

  
    
    
    create temporary table
      "fct_transactions__dbt_tmp_2d24c5a1_2c51_42ef_922b_46eb0d15a63b"
  
    as (
      

with transactions as (
    select
        id
        , t.initiated_by as user_id
        , t.account_id
        , t.txn_type
        , t.status
        , t.amount
        , t.currency
        , t.destination_account_iban
        , t.description
        , t.failure_reason
        , t.reverse_transaction_id
        , t.created_at as transaction_created_at
        , t.completed_at as transaction_completed_at
        , t.loaded_at as transaction_loaded_at
    from "warehouse"."main_silver"."transactions" t
    
    where loaded_at > (select coalesce(max(transaction_loaded_at), timestamp '1900-01-01') from "warehouse"."main_gold"."fct_transactions")
    
)

select t.id
    , t.user_id
    , t.account_id as source_account_id
    , a.iban as source_account_iban
    , t.txn_type
    , t.status
    , t.amount
    , t.currency
    , t.destination_account_iban
    , case when txn_type = 'transfer' then coalesce(da.id, cast('00000000-0000-0000-0000-000000000000' as uuid)) else null end as destination_account_id
    , case when txn_type = 'transfer' and da.id is null then true else false end as is_external_destination_account
    , t.description
    , t.failure_reason
    , t.reverse_transaction_id
    , t.transaction_created_at
    , t.transaction_completed_at
    -- join to dim_date: created_date for when transactions were made,
    -- completed_date for when they settled (null while still pending)
    , cast(t.transaction_created_at as date) as created_date
    , cast(t.transaction_completed_at as date) as completed_date
    , t.transaction_loaded_at
from transactions t
left join "warehouse"."main_silver"."accounts" a on a.id = t.account_id
left join "warehouse"."main_silver"."accounts" da on da.iban = t.destination_account_iban
    );
  
    
  ;


    MERGE INTO "warehouse"."main_gold"."fct_transactions" AS DBT_INTERNAL_DEST
        USING "fct_transactions__dbt_tmp_2d24c5a1_2c51_42ef_922b_46eb0d15a63b" AS DBT_INTERNAL_SOURCE
        
            
                
            
        
        ON (DBT_INTERNAL_SOURCE.id = DBT_INTERNAL_DEST.id)
    
    WHEN MATCHED
    THEN
        UPDATE BY NAME
    WHEN NOT MATCHED
        
    THEN
        INSERT BY NAME

  ;

-- created_at: 2026-12-01T19:04:21.657979214+00:00
-- finished_at: 2026-12-01T19:04:21.774121047+00:00
-- elapsed: 116ms
-- outcome: success
-- dialect: duckdb
-- node_id: model.banking_app.fct_login_events
-- query_id: not available
-- desc: execute adapter call
/* {"app": "dbt", "dbt_version": "2.0.0", "node_id": "model.banking_app.fct_login_events", "profile_name": "banking_app", "target_name": "dev"} */

  
    
    
    create temporary table
      "fct_login_events__dbt_tmp_7340167a_6e8f_4991_9105_b30aa98819b2"
  
    as (
      

-- One row per login, logout or registration event.
--
-- An event log, so it's a fact rather than a dimension: it grows with traffic,
-- and hanging it off dim_users would repeat every other fact's rows once per
-- login. Joins to dim_users on user_id and dim_date on event_date. It's what the
-- fraud dashboard reads for login bursts and failed logins before a transaction.
--
-- Incremental on silver's loaded_at, the same pattern as fct_ledger_entries.

with activity as (
    select *
    from "warehouse"."main_silver"."user_accountactivity"
    
    where loaded_at > (select coalesce(max(loaded_at), timestamp '1900-01-01') from "warehouse"."main_gold"."fct_login_events")
    
)

select id
    , cast(initiated_by as uuid) as user_id
    , activity
    , activity_outcome
    , outcome_reason
    -- flags so dashboards and the chatbot can count with a simple filter,
    -- e.g. count(*) filter (where is_failed_login)
    , activity = 'login' as is_login
    , activity_outcome = 'success' as is_success
    , activity = 'login' and activity_outcome = 'failed' as is_failed_login
    , created_at
    -- joins to dim_date
    , cast(created_at as date) as event_date
    , loaded_at
from activity
    );
  
    
  ;


    MERGE INTO "warehouse"."main_gold"."fct_login_events" AS DBT_INTERNAL_DEST
        USING "fct_login_events__dbt_tmp_7340167a_6e8f_4991_9105_b30aa98819b2" AS DBT_INTERNAL_SOURCE
        
            
                
            
        
        ON (DBT_INTERNAL_SOURCE.id = DBT_INTERNAL_DEST.id)
    
    WHEN MATCHED
    THEN
        UPDATE BY NAME
    WHEN NOT MATCHED
        
    THEN
        INSERT BY NAME

  ;

-- created_at: 2026-12-01T19:04:21.680103047+00:00
-- finished_at: 2026-12-01T19:04:21.774422547+00:00
-- elapsed: 94ms
-- outcome: success
-- dialect: duckdb
-- node_id: model.banking_app.bridge_account_holders
-- query_id: not available
-- desc: execute adapter call
/* {"app": "dbt", "dbt_version": "2.0.0", "node_id": "model.banking_app.bridge_account_holders", "profile_name": "banking_app", "target_name": "dev"} */

      drop table if exists "warehouse"."main_gold"."bridge_account_holders__dbt_backup" cascade
    ;

-- created_at: 2026-12-01T19:04:21.687685839+00:00
-- finished_at: 2026-12-01T19:04:21.775193422+00:00
-- elapsed: 87ms
-- outcome: success
-- dialect: duckdb
-- node_id: model.banking_app.dim_users
-- query_id: not available
-- desc: execute adapter call
/* {"app": "dbt", "dbt_version": "2.0.0", "node_id": "model.banking_app.dim_users", "profile_name": "banking_app", "target_name": "dev"} */

  
    
    
    create  table
      "warehouse"."main_gold"."dim_users__dbt_tmp"
  
    as (
      

-- One row per user. Rebuilt in full each run: it is small, deleted users drop
-- out automatically, and age moves on with time even when a user's row doesn't
-- change, which an incremental model would never pick up.
--
-- No direct identifiers (name, email, phone, address, exact date of birth):
-- gold feeds the dashboard and the analytics chatbot, and neither needs them.
-- They stay in silver.users.

select id
    , status
    , date_part('year', age(current_date, date_of_birth)) as age_years
    , case
        when age_years < 25 then '18-24'
        when age_years < 35 then '25-34'
        when age_years < 45 then '35-44'
        when age_years < 55 then '45-54'
        when age_years < 65 then '55-64'
        else '65+'
      end as age_band
    , created_at as customer_since
    , updated_at
from "warehouse"."main_silver"."users"
    );
  
    
  ;

-- created_at: 2026-12-01T19:04:21.775590089+00:00
-- finished_at: 2026-12-01T19:04:21.775850255+00:00
-- elapsed: 260us
-- outcome: success
-- dialect: duckdb
-- node_id: model.banking_app.dim_users
-- query_id: not available
-- desc: execute adapter call
/* {"app": "dbt", "dbt_version": "2.0.0", "node_id": "model.banking_app.dim_users", "profile_name": "banking_app", "target_name": "dev"} */

    SELECT index_name
    FROM duckdb_indexes()
    WHERE schema_name = 'main_gold'
      AND table_name = 'dim_users'
  ;

-- created_at: 2026-12-01T19:04:21.776167339+00:00
-- finished_at: 2026-12-01T19:04:21.776739547+00:00
-- elapsed: 572us
-- outcome: success
-- dialect: duckdb
-- node_id: model.banking_app.dim_users
-- query_id: not available
-- desc: execute adapter call
/* {"app": "dbt", "dbt_version": "2.0.0", "node_id": "model.banking_app.dim_users", "profile_name": "banking_app", "target_name": "dev"} */

    SELECT COUNT(*) as remaining_indexes
    FROM duckdb_indexes()
    WHERE schema_name = 'main_gold'
      AND table_name = 'dim_users'
  ;

-- created_at: 2026-12-01T19:04:21.774160380+00:00
-- finished_at: 2026-12-01T19:04:21.776816797+00:00
-- elapsed: 2ms
-- outcome: success
-- dialect: duckdb
-- node_id: model.banking_app.fct_ledger_entries
-- query_id: not available
-- desc: execute adapter call
/* {"app": "dbt", "dbt_version": "2.0.0", "node_id": "model.banking_app.fct_ledger_entries", "profile_name": "banking_app", "target_name": "dev"} */

    
      select
          column_name,
          data_type,
          character_maximum_length,
          numeric_precision,
          numeric_scale

      from system.information_schema.columns
      where table_name = 'fct_ledger_entries'
      
      and lower(table_schema) = 'main_gold'
      
      
      and lower(table_catalog) = 'warehouse'
      
      order by ordinal_position

    
  ;

-- created_at: 2026-12-01T19:04:21.777265922+00:00
-- finished_at: 2026-12-01T19:04:21.778357755+00:00
-- elapsed: 1ms
-- outcome: success
-- dialect: duckdb
-- node_id: model.banking_app.dim_users
-- query_id: not available
-- desc: execute adapter call
/* {"app": "dbt", "dbt_version": "2.0.0", "node_id": "model.banking_app.dim_users", "profile_name": "banking_app", "target_name": "dev"} */
alter table "warehouse"."main_gold"."dim_users" rename to "dim_users__dbt_backup";

-- created_at: 2026-12-01T19:04:21.778829089+00:00
-- finished_at: 2026-12-01T19:04:21.779876714+00:00
-- elapsed: 1ms
-- outcome: success
-- dialect: duckdb
-- node_id: model.banking_app.dim_users
-- query_id: not available
-- desc: execute adapter call
/* {"app": "dbt", "dbt_version": "2.0.0", "node_id": "model.banking_app.dim_users", "profile_name": "banking_app", "target_name": "dev"} */
alter table "warehouse"."main_gold"."dim_users__dbt_tmp" rename to "dim_users";

-- created_at: 2026-12-01T19:04:21.780666922+00:00
-- finished_at: 2026-12-01T19:04:21.781876922+00:00
-- elapsed: 1ms
-- outcome: success
-- dialect: duckdb
-- node_id: model.banking_app.dim_users
-- query_id: not available
-- desc: execute adapter call
/* {"app": "dbt", "dbt_version": "2.0.0", "node_id": "model.banking_app.dim_users", "profile_name": "banking_app", "target_name": "dev"} */

      drop table if exists "warehouse"."main_gold"."dim_users__dbt_backup" cascade
    ;

-- created_at: 2026-12-01T19:04:21.780882547+00:00
-- finished_at: 2026-12-01T19:04:21.785671339+00:00
-- elapsed: 4ms
-- outcome: success
-- dialect: duckdb
-- node_id: model.banking_app.dim_accounts
-- query_id: not available
-- desc: execute adapter call
/* {"app": "dbt", "dbt_version": "2.0.0", "node_id": "model.banking_app.dim_accounts", "profile_name": "banking_app", "target_name": "dev"} */

  
    
    
    create  table
      "warehouse"."main_gold"."dim_accounts__dbt_tmp"
  
    as (
      

-- One row per account, plus one "External account" row that the facts point at
-- for IBANs this bank doesn't hold. Rebuilt in full each run: it is small, and
-- it reads two silver tables, so an incremental filter on one would miss
-- changes in the other (a new primary holder, for example).

with primary_holders as (
    select account_id
        , user_id
    from "warehouse"."main_gold"."bridge_account_holders"
    where relationship = 'primary'
    -- Postgres doesn't enforce one primary per account; keep the earliest so
    -- this join can never duplicate an account
    qualify row_number() over (partition by account_id order by holder_since) = 1
)

select a.id
    , a.iban
    , a.account_type
    , a.status
    , a.is_internal
    , false as is_external
    , p.user_id as primary_user_id
    -- as of the last run; balances over time belong in a balance fact
    , a.balance as current_balance
    , a.created_at
    , a.updated_at
from "warehouse"."main_silver"."accounts" a
left join primary_holders p on p.account_id = a.id

union all by name

select cast('00000000-0000-0000-0000-000000000000' as uuid) as id
    , 'external' as account_type
    , false as is_internal
    , true as is_external
    );
  
    
  ;

-- created_at: 2026-12-01T19:04:21.786054547+00:00
-- finished_at: 2026-12-01T19:04:21.786285297+00:00
-- elapsed: 230us
-- outcome: success
-- dialect: duckdb
-- node_id: model.banking_app.dim_accounts
-- query_id: not available
-- desc: execute adapter call
/* {"app": "dbt", "dbt_version": "2.0.0", "node_id": "model.banking_app.dim_accounts", "profile_name": "banking_app", "target_name": "dev"} */

    SELECT index_name
    FROM duckdb_indexes()
    WHERE schema_name = 'main_gold'
      AND table_name = 'dim_accounts'
  ;

-- created_at: 2026-12-01T19:04:21.786568964+00:00
-- finished_at: 2026-12-01T19:04:21.787026589+00:00
-- elapsed: 457us
-- outcome: success
-- dialect: duckdb
-- node_id: model.banking_app.dim_accounts
-- query_id: not available
-- desc: execute adapter call
/* {"app": "dbt", "dbt_version": "2.0.0", "node_id": "model.banking_app.dim_accounts", "profile_name": "banking_app", "target_name": "dev"} */

    SELECT COUNT(*) as remaining_indexes
    FROM duckdb_indexes()
    WHERE schema_name = 'main_gold'
      AND table_name = 'dim_accounts'
  ;

-- created_at: 2026-12-01T19:04:21.787557297+00:00
-- finished_at: 2026-12-01T19:04:21.794204589+00:00
-- elapsed: 6ms
-- outcome: success
-- dialect: duckdb
-- node_id: model.banking_app.dim_accounts
-- query_id: not available
-- desc: execute adapter call
/* {"app": "dbt", "dbt_version": "2.0.0", "node_id": "model.banking_app.dim_accounts", "profile_name": "banking_app", "target_name": "dev"} */
alter table "warehouse"."main_gold"."dim_accounts" rename to "dim_accounts__dbt_backup";

-- created_at: 2026-12-01T19:04:21.796244130+00:00
-- finished_at: 2026-12-01T19:04:21.796672755+00:00
-- elapsed: 428us
-- outcome: success
-- dialect: duckdb
-- node_id: model.banking_app.dim_accounts
-- query_id: not available
-- desc: execute adapter call
/* {"app": "dbt", "dbt_version": "2.0.0", "node_id": "model.banking_app.dim_accounts", "profile_name": "banking_app", "target_name": "dev"} */
alter table "warehouse"."main_gold"."dim_accounts__dbt_tmp" rename to "dim_accounts";

-- created_at: 2026-12-01T19:04:21.797473339+00:00
-- finished_at: 2026-12-01T19:04:21.798566130+00:00
-- elapsed: 1ms
-- outcome: success
-- dialect: duckdb
-- node_id: model.banking_app.dim_accounts
-- query_id: not available
-- desc: execute adapter call
/* {"app": "dbt", "dbt_version": "2.0.0", "node_id": "model.banking_app.dim_accounts", "profile_name": "banking_app", "target_name": "dev"} */

      drop table if exists "warehouse"."main_gold"."dim_accounts__dbt_backup" cascade
    ;

-- created_at: 2026-12-01T19:04:21.779985714+00:00
-- finished_at: 2026-12-01T19:04:21.808940547+00:00
-- elapsed: 28ms
-- outcome: success
-- dialect: duckdb
-- node_id: model.banking_app.fct_ledger_entries
-- query_id: not available
-- desc: execute adapter call
/* {"app": "dbt", "dbt_version": "2.0.0", "node_id": "model.banking_app.fct_ledger_entries", "profile_name": "banking_app", "target_name": "dev"} */

  
    
    
    create temporary table
      "fct_ledger_entries__dbt_tmp_7d183c82_6b07_4675_a42d_81fe6c2e0621"
  
    as (
      

-- One row per ledger posting: the most detailed financial record, and the core
-- fact of the gold layer. Every transaction posts two or more entries (double
-- entry), so this is a finer grain than transactions.
--
-- Incremental: each run picks up every silver ledger row merged since this
-- table was last built, using silver's loaded_at. A silver replay or a late
-- bronze file then flows through here with no date logic of its own.

with ledger as (
    select *
    from "warehouse"."main_silver"."ledger_entries"
    
    where loaded_at > (select coalesce(max(loaded_at), timestamp '1900-01-01') from "warehouse"."main_gold"."fct_ledger_entries")
    
)

select l.id
    , cast(l.transaction_id as uuid) as transaction_id
    -- Entries booked against an IBAN this bank doesn't hold (a transfer out) get
    -- the shared external-account id, so joins to dim_accounts never drop them.
    , coalesce(a.id, cast('00000000-0000-0000-0000-000000000000' as uuid)) as account_id
    , l.account_iban
    , a.id is null as is_external_account
    -- the transaction type never changes after creation, so it is safe to keep
    -- on the fact; status does change, so it belongs on fct_transactions instead
    , t.txn_type
    , t.currency
    , l.direction
    , l.amount
    -- Credits add to an account's balance and debits subtract from it. Summed
    -- per account this is the balance change; summed per transaction it is 0.
    , case when l.direction = 'C' then l.amount else -l.amount end as signed_amount
    , l.balance_after
    , l.created_at
    -- joins to dim_date
    , cast(l.created_at as date) as entry_date
    , l.loaded_at
from ledger l
left join "warehouse"."main_silver"."accounts" a on a.iban = l.account_iban
left join "warehouse"."main_silver"."transactions" t on t.id = cast(l.transaction_id as uuid)
    );
  
    
  ;


    MERGE INTO "warehouse"."main_gold"."fct_ledger_entries" AS DBT_INTERNAL_DEST
        USING "fct_ledger_entries__dbt_tmp_7d183c82_6b07_4675_a42d_81fe6c2e0621" AS DBT_INTERNAL_SOURCE
        
            
                
            
        
        ON (DBT_INTERNAL_SOURCE.id = DBT_INTERNAL_DEST.id)
    
    WHEN MATCHED
    THEN
        UPDATE BY NAME
    WHEN NOT MATCHED
        
    THEN
        INSERT BY NAME

  ;

