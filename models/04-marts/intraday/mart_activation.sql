with first_activation as (
    select
        account_id,
        min(occurred_at) as activated_at
    from {{ ref('ref_product_events') }}
    where event_name = '{{ var("activation_event") }}'
    group by 1
)

select
    accounts.account_id,
    date(accounts.created_at) as created_date,
    signups.channel as acquisition_channel,
    first_activation.activated_at,
    first_activation.activated_at is not null
        and date(first_activation.activated_at) <= date_add(
            date(accounts.created_at),
            interval {{ var('activation_window_days') }} day
        ) as activated_in_window
from {{ ref('dim_accounts') }} as accounts
left join {{ ref('ref_signups') }} as signups
    on accounts.account_id = signups.account_id
left join first_activation
    on accounts.account_id = first_activation.account_id
