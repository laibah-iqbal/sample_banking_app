{{ config(
    unique_key='id'
) }}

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
    from {{ ref('transactions') }} t
    {% if is_incremental() %}
    where loaded_at > (select coalesce(max(transaction_loaded_at), timestamp '1900-01-01') from {{ this }})
    {% endif %}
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
    , case when txn_type = 'transfer' then coalesce(da.id, {{ external_account_id() }}) else null end as destination_account_id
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
left join {{ ref('accounts') }} a on a.id = t.account_id
left join {{ ref('accounts') }} da on da.iban = t.destination_account_iban