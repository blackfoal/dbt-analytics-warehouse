with window_activity as (
    select
        account_id,
        sum(event_count) as events,
        sum(active_users) as active_user_days
    from {{ ref('fact_account_activity') }}
    where activity_date >= date_sub(
        current_date(),
        interval {{ var('product_health_lookback_days') }} day
    )
    group by 1
)

select
    current_date() as as_of_date,
    count(distinct accounts.account_id) as accounts,
    count(distinct window_activity.account_id) as active_accounts,
    coalesce(sum(window_activity.events), 0) as events,
    safe_divide(
        count(distinct window_activity.account_id),
        count(distinct accounts.account_id)
    ) as active_account_share
from {{ ref('dim_accounts') }} as accounts
left join window_activity
    on accounts.account_id = window_activity.account_id
