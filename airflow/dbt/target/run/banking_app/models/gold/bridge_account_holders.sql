
  
    
    
    create  table
      "warehouse"."main_gold"."bridge_account_holders__dbt_tmp"
  
    as (
      

-- One row per user-account link: the many-to-many between dim_users and
-- dim_accounts.
--
-- Rebuilt in full on every run rather than incrementally, because each row's
-- ownership_share depends on the other holders of the same account: adding or
-- removing one holder changes the share on every other row of that account,
-- and an incremental merge would only rewrite the row that changed.
--
-- Joining a fact through this bridge repeats each account's rows once per
-- holder, so totals by user double count joint accounts. Either multiply amounts
-- by ownership_share, or filter on relationship when the question is about
-- access rather than money ("who can see this account").

with holders as (
    select cast(account_id as uuid) as account_id
        , cast(user_id as uuid) as user_id
        , relationship
        -- primary and joint holders own the money; a beneficiary doesn't
        , relationship in ('primary', 'joint') as is_owner
        , created_at
    from "warehouse"."main_silver"."account_holders"
)

select account_id
    , user_id
    , relationship
    , is_owner
    -- Each owner's share of the account: 1 for a sole owner, 0.5 each on a joint
    -- account, 0 for a beneficiary. Owners' shares add up to 1 per account, so
    -- amounts allocated with it add back up to the account total.
    , case
        when is_owner then 1.0 / count(*) filter (where is_owner) over (partition by account_id)
        else 0
      end as ownership_share
    , created_at as holder_since
from holders
    );
  
    
  