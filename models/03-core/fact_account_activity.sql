{{
    config(
        materialized='incremental',
        incremental_strategy='merge',
        unique_key=['account_id', 'activity_date'],
        partition_by={
            'field': 'activity_date',
            'data_type': 'date',
            'granularity': 'day'
        }
    )
}}

with events as (
    select
        account_id,
        user_id,
        date(occurred_at) as activity_date
    from {{ ref('ref_product_events') }}
    {% if is_incremental() %}
        where date(occurred_at) >= date_sub(
            current_date(),
            interval {{ var('activity_incremental_lookback_days') }} day
        )
    {% endif %}
)

select
    account_id,
    activity_date,
    count(*) as event_count,
    count(distinct user_id) as active_users
from events
group by 1, 2
