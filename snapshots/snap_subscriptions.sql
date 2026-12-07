{% snapshot snap_subscriptions %}

{{
    config(
        target_schema='snapshots',
        unique_key='subscription_id',
        strategy='timestamp',
        updated_at='updated_at',
        tags=['snapshot_morning']
    )
}}

select * from {{ ref('ref_subscriptions') }}

{% endsnapshot %}
