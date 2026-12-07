select
    plan_code,
    plan_name,
    count(distinct account_id) as live_accounts,
    sum(mrr) as mrr
from {{ ref('fact_subscriptions') }}
where is_live
group by 1, 2
