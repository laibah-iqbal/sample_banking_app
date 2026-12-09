
  
    
    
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

  