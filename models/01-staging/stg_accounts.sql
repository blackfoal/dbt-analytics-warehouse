select
    cast(account_id as string) as account_id,
    account_name,
    upper(country_code) as country_code,
    created_at,
    updated_at
from {{ source('app', 'accounts') }}
where account_id is not null
