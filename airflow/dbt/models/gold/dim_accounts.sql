{{ config(
    materialized='table'
) }}

-- One row per account, plus one "External account" row that the facts point at
-- for IBANs this bank doesn't hold. Rebuilt in full each run: it is small, and
-- it reads two silver tables, so an incremental filter on one would miss
-- changes in the other (a new primary holder, for example).

with primary_holders as (
    select account_id
        , user_id
    from {{ ref('bridge_account_holders') }}
    where relationship = 'primary'
    -- Postgres doesn't enforce one primary per account; keep the earliest so
    -- this join can never duplicate an account
    qualify row_number() over (partition by account_id order by holder_since) = 1
)

select a.id
    , a.iban
    , a.account_type
    , a.status
    , a.is_internal
    , false as is_external
    , p.user_id as primary_user_id
    -- as of the last run; balances over time belong in a balance fact
    , a.balance as current_balance
    , a.created_at
    , a.updated_at
from {{ ref('accounts') }} a
left join primary_holders p on p.account_id = a.id

union all by name

select {{ external_account_id() }} as id
    , 'external' as account_type
    , false as is_internal
    , true as is_external
