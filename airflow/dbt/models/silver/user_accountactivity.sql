{{ config(
    unique_key='id',
    post_hook="delete from {{ this }} where is_deleted = 1"
) }}

-- Login and logout activity. Append-only like the ledger, so the dedup only
-- guards against the same row arriving twice. Same incremental pattern as
-- silver/transactions.sql.
select id
    , initiated_by
    , activity
    , activity_outcome
    , outcome_reason
    , created_at
    , is_deleted
    , lsn
    -- when a run last merged this row; gold models use it to pick up only rows
    -- that changed since their own last build
    , cast('{{ run_started_at.strftime("%Y-%m-%d %H:%M:%S") }}' as timestamp) as loaded_at
from {{ ref('stg_accountactivity') }}
{% if is_incremental() %}
where event_date >= date '{{ run_date() }}'
{% endif %}
qualify row_number() over (partition by id order by lsn desc) = 1
