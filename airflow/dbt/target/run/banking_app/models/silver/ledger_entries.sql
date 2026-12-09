
  
    
    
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

  