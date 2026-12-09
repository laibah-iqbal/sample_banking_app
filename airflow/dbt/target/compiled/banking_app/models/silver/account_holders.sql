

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
    , cast('2026-12-01 19:04:15' as timestamp) as loaded_at
from "warehouse"."main"."stg_accountholders"

where event_date >= date '2026-11-30'

qualify row_number() over (partition by user_id, account_id order by lsn desc) = 1