
  
    
    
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

  