{{ config(severity='warn') }}

-- A plan_code missing from the catalogue is a data issue, not a broken build.
select
    subscription_id,
    plan_code
from {{ ref('ref_subscriptions') }}
where plan_name is null
