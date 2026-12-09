{{ config(
    unique_key='id',
    post_hook="delete from {{ this }} where is_deleted = 1"
) }}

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
    , cast('{{ run_started_at.strftime("%Y-%m-%d %H:%M:%S") }}' as timestamp) as loaded_at
from {{ ref('stg_accounts') }}
{% if is_incremental() %}
where event_date >= date '{{ run_date() }}'
{% endif %}
qualify row_number() over (partition by id order by lsn desc) = 1
