{{ config(
    unique_key='id'
) }}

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
    from {{ ref('user_accountactivity') }}
    {% if is_incremental() %}
    where loaded_at > (select coalesce(max(loaded_at), timestamp '1900-01-01') from {{ this }})
    {% endif %}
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
