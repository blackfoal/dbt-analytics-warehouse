with live_subscriptions as (
    select * from {{ ref('fact_subscriptions') }}
    where is_live
),

live_mrr as (
    select
        account_id,
        sum(mrr) as mrr
    from live_subscriptions
    group by 1
),

primary_plan as (
    select
        account_id,
        plan_code
    from live_subscriptions
    qualify row_number() over (
        partition by account_id
        order by mrr desc, subscription_id
    ) = 1
),

activation as (
    select
        account_id,
        min(occurred_at) as activated_at
    from {{ ref('ref_product_events') }}
    where event_name = '{{ var("activation_event") }}'
    group by 1
),

recent_activity as (
    select
        account_id,
        sum(event_count) as events_lookback
    from {{ ref('fact_account_activity') }}
    where activity_date >= date_sub(current_date(), interval {{ var('activity_lookback_days') }} day)
    group by 1
)

select
    accounts.account_id,
    accounts.account_name,
    accounts.region,
    accounts.country_code,
    accounts.created_at,
    signups.channel as acquisition_channel,
    primary_plan.plan_code,
    coalesce(live_mrr.mrr, 0) as mrr,
    activation.activated_at,
    activation.activated_at is not null as is_activated,
    coalesce(recent_activity.events_lookback, 0) as events_lookback
from {{ ref('dim_accounts') }} as accounts
left join {{ ref('ref_signups') }} as signups
    on accounts.account_id = signups.account_id
left join live_mrr
    on accounts.account_id = live_mrr.account_id
left join primary_plan
    on accounts.account_id = primary_plan.account_id
left join activation
    on accounts.account_id = activation.account_id
left join recent_activity
    on accounts.account_id = recent_activity.account_id
