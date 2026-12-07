with accounts as (
    select * from {{ ref('stg_accounts') }}
),

countries as (
    select * from {{ ref('country_groups') }}
)

select
    accounts.account_id,
    accounts.account_name,
    accounts.country_code,
    coalesce(countries.country_name, 'Unknown') as country_name,
    coalesce(countries.region, 'Unknown') as region,
    accounts.created_at,
    accounts.updated_at
from accounts
left join countries
    on accounts.country_code = countries.country_code
