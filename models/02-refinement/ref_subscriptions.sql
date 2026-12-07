with subscriptions as (
    select * from {{ ref('stg_subscriptions') }}
),

plans as (
    select * from {{ ref('plan_catalogue') }}
)

select
    subscriptions.subscription_id,
    subscriptions.account_id,
    subscriptions.plan_code,
    plans.plan_name,
    coalesce(plans.is_paid, false) as is_paid,
    subscriptions.status,
    subscriptions.mrr,
    subscriptions.started_at,
    subscriptions.ended_at,
    subscriptions.updated_at,
    subscriptions.status = 'active' and subscriptions.ended_at is null as is_live
from subscriptions
left join plans
    on subscriptions.plan_code = plans.plan_code
