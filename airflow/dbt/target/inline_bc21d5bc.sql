
select 'stg_transactions' as model, (select count(*) from {{ ref('stg_transactions') }}) as stg_rows, (select count(distinct coalesce(after.id, before.id)) from {{ source('minio_raw','transactions') }}) as bronze_keys
union all select 'stg_accounts', (select count(*) from {{ ref('stg_accounts') }}), (select count(distinct coalesce(after.id, before.id)) from {{ source('minio_raw','accounts') }})
union all select 'stg_users', (select count(*) from {{ ref('stg_users') }}), (select count(distinct coalesce(after.id, before.id)) from {{ source('minio_raw','users') }})
union all select 'stg_accountholders', (select count(*) from {{ ref('stg_accountholders') }}), (select count(distinct (coalesce(after.user_id, before.user_id), coalesce(after.account_id, before.account_id))) from {{ source('minio_raw','account_holders') }})
union all select 'stg_ledger', (select count(*) from {{ ref('stg_ledger') }}), (select count(distinct coalesce(after.id, before.id)) from {{ source('minio_raw','ledger_entries') }})
union all select 'stg_accountactivity', (select count(*) from {{ ref('stg_accountactivity') }}), (select count(distinct coalesce(after.id, before.id)) from {{ source('minio_raw','user_accountactivity') }})
