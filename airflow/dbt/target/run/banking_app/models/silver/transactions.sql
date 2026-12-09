
  
    
    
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

  