-- Live and historical MRR must never be negative.
select
    subscription_id,
    mrr
from {{ ref('fact_subscriptions') }}
where mrr < 0
