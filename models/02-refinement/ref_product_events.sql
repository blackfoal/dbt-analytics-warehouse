select
    event_id,
    account_id,
    user_id,
    event_name,
    occurred_at
from {{ ref('stg_product_events') }}
where event_name in (
    'signed_up',
    'project_created',
    'invite_sent',
    'subscription_started'
)
