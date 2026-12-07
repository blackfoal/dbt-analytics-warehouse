select
    subscription_id,
    account_id,
    plan_code,
    plan_name,
    is_paid,
    status,
    mrr,
    started_at,
    ended_at,
    is_live,
    updated_at
from {{ ref('ref_subscriptions') }}
