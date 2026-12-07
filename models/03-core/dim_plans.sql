select
    plan_code,
    plan_name,
    monthly_price,
    is_paid
from {{ ref('plan_catalogue') }}
