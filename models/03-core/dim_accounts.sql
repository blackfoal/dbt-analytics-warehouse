select
    account_id,
    account_name,
    country_code,
    country_name,
    region,
    created_at,
    updated_at
from {{ ref('ref_accounts') }}
