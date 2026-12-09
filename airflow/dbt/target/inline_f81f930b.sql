
with ev as (
  select 'u' as op, {'id': 'a', 'updated_at': '2026-01-01T00:00:00Z'} as after, null::struct(id varchar, updated_at varchar) as before, 100 as lsn
  union all
  select 'd', null::struct(id varchar, updated_at varchar), {'id': 'a', 'updated_at': null}, 200
)
select 'order by updated_at (old)' as ordering, op as winning_op, case when op = 'd' then 1 else 0 end as is_deleted
from (select *, cast(after.updated_at as timestamp) as updated_at from ev)
qualify row_number() over (partition by coalesce(after.id, before.id) order by updated_at desc) = 1
union all
select 'order by lsn (new)', op, case when op = 'd' then 1 else 0 end
from ev
qualify row_number() over (partition by coalesce(after.id, before.id) order by lsn desc) = 1
