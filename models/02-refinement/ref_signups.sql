with signups as (
    select * from {{ ref('stg_signups') }}
),

channels as (
    select * from {{ ref('channel_map') }}
),

ranked as (
    select
        signups.signup_id,
        signups.account_id,
        signups.utm_source,
        signups.utm_medium,
        coalesce(channels.channel, 'unattributed') as channel,
        signups.signed_up_at,
        row_number() over (
            partition by signups.account_id
            order by signups.signed_up_at
        ) as signup_rank
    from signups
    left join channels
        on signups.utm_source = channels.utm_source
        and signups.utm_medium = channels.utm_medium
)

select
    signup_id,
    account_id,
    utm_source,
    utm_medium,
    channel,
    signed_up_at
from ranked
where signup_rank = 1
