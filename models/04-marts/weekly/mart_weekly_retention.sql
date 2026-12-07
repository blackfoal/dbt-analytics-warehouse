with cohorts as (
    select
        account_id,
        date_trunc(date(created_at), week) as cohort_week
    from {{ ref('dim_accounts') }}
),

active_weeks as (
    select distinct
        account_id,
        date_trunc(activity_date, week) as activity_week
    from {{ ref('fact_account_activity') }}
)

select
    cohorts.cohort_week,
    date_diff(active_weeks.activity_week, cohorts.cohort_week, week) as week_number,
    count(distinct cohorts.account_id) as accounts
from cohorts
inner join active_weeks
    on cohorts.account_id = active_weeks.account_id
where date_diff(active_weeks.activity_week, cohorts.cohort_week, week) between 0 and 12
group by 1, 2
