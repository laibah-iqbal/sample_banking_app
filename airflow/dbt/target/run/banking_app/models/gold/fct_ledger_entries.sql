
  
    
    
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

  