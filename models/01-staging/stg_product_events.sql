select
    cast(event_id as string) as event_id,
    cast(account_id as string) as account_id,
    cast(user_id as string) as user_id,
    lower(event_name) as event_name,
    occurred_at
from {{ source('app', 'product_events') }}
where event_id is not null
    and occurred_at is not null
