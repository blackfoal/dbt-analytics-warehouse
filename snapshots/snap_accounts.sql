{% snapshot snap_accounts %}

{{
    config(
        target_schema='snapshots',
        unique_key='account_id',
        strategy='timestamp',
        updated_at='updated_at',
        tags=['snapshot_morning']
    )
}}

select * from {{ ref('ref_accounts') }}

{% endsnapshot %}
