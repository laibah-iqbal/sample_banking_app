
  
    
    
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

  