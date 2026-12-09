{{ config(
    unique_key='id',
    post_hook="delete from {{ this }} where is_deleted = 1"
) }}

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
    , cast('{{ run_started_at.strftime("%Y-%m-%d %H:%M:%S") }}' as timestamp) as loaded_at
from {{ ref('stg_users') }}
{% if is_incremental() %}
where event_date >= date '{{ run_date() }}'
{% endif %}
qualify row_number() over (partition by id order by lsn desc) = 1
