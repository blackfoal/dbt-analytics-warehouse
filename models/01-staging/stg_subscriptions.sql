select
    cast(subscription_id as string) as subscription_id,
    cast(account_id as string) as account_id,
    lower(plan_code) as plan_code,
    lower(status) as status,
    {{ cents_to_amount('mrr_cents') }} as mrr,
    started_at,
    ended_at,
    updated_at
from {{ source('billing', 'subscriptions') }}
where subscription_id is not null
