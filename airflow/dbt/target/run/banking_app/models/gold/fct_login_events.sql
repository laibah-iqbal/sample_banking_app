
  
    
    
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

  