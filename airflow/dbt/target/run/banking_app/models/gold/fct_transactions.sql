
  
    
    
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

  