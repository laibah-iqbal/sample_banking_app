{{ config(
    unique_key=['user_id', 'account_id'],
    post_hook="delete from {{ this }} where is_deleted = 1"
) }}

-- Current state of each user-account link. Same incremental pattern as
-- silver/transactions.sql, keyed on the composite primary key (user_id, account_id).
select user_id
    , account_id
    , relationship
    , created_at
    , updated_at
    , is_deleted
    , lsn
    -- when a run last merged this row; gold models use it to pick up only rows
    -- that changed since their own last build
    , cast('{{ run_started_at.strftime("%Y-%m-%d %H:%M:%S") }}' as timestamp) as loaded_at
from {{ ref('stg_accountholders') }}
{% if is_incremental() %}
where event_date >= date '{{ run_date() }}'
{% endif %}
qualify row_number() over (partition by user_id, account_id order by lsn desc) = 1
