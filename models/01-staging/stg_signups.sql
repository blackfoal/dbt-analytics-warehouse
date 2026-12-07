select
    cast(signup_id as string) as signup_id,
    cast(account_id as string) as account_id,
    lower(coalesce(utm_source, '(direct)')) as utm_source,
    lower(coalesce(utm_medium, '(none)')) as utm_medium,
    signed_up_at
from {{ source('marketing', 'signups') }}
where account_id is not null
