{{ config(
    unique_key='id',
    post_hook="delete from {{ this }} where is_deleted = 1"
) }}

-- Ledger entries. The table is append-only, so the dedup normally has nothing to
-- collapse, but it still guards against the same row arriving twice, for example
-- when Debezium re-snapshots the table. Same incremental pattern as
-- silver/transactions.sql.
select cast(id as bigint) as id
    , cast(transaction_id as uuid) as transaction_id
    , account_iban
    , direction
    , cast(amount as numeric(38, 2)) as amount
    , cast(balance_after as numeric(38, 2)) as balance_after
    , cast(created_at as timestamp) as created_at
    , is_deleted
    , lsn
    -- when a run last merged this row; gold models use it to pick up only rows
    -- that changed since their own last build
    , cast('{{ run_started_at.strftime("%Y-%m-%d %H:%M:%S") }}' as timestamp) as loaded_at
from {{ ref('stg_ledger') }}
{% if is_incremental() %}
where event_date >= date '{{ run_date() }}'
{% endif %}
qualify row_number() over (partition by id order by lsn desc) = 1
