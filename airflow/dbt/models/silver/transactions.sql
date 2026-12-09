{{ config(
    unique_key='id',
    post_hook="delete from {{ this }} where is_deleted = 1"
) }}

-- Current state of each transaction.
--
-- First run: every event in bronze. Daily runs: only events in bronze folders
-- from run_date() onwards (yesterday by default), so DuckDB skips the older
-- folders. The filter has to come before the qualify for that to work.
--
-- Each transaction's newest change among those events is merged in. If that
-- change is a delete, the post-hook removes the row, so is_deleted is always 0
-- once a run finishes; it is only kept for the hook to read.
select id
    , idempotency_key
    , cast(initiated_by as uuid) as initiated_by
    , cast(account_id as uuid) as account_id
    , txn_type
    , status
    , cast(amount as numeric(38, 2)) as amount
    , currency
    , destination_account_iban
    , description
    , failure_reason
    , cast(reverse_transaction_id as uuid) as reverse_transaction_id
    , cast(created_at as timestamp) as created_at
    , cast(updated_at as timestamp) as updated_at
    , cast(completed_at as timestamp) as completed_at
    , is_deleted
    -- the commit position of the change applied, for tracing a row back to bronze
    , lsn
    -- when a run last merged this row; gold models use it to pick up only rows
    -- that changed since their own last build
    , cast('{{ run_started_at.strftime("%Y-%m-%d %H:%M:%S") }}' as timestamp) as loaded_at
from {{ ref('stg_transactions') }}
{% if is_incremental() %}
where event_date >= date '{{ run_date() }}'
{% endif %}
qualify row_number() over (partition by id order by lsn desc) = 1
