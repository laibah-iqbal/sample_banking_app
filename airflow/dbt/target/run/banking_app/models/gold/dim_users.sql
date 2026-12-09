
  
    
    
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
  
    
  