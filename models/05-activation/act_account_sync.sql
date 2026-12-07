select
    account_id,
    plan_code,
    mrr,
    acquisition_channel,
    region,
    is_activated,
    events_lookback
from {{ ref('mart_account_360') }}
