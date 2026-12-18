with source as (
    select * from {{ source('raw', 'website_sessions') }}
),

renamed as (
    select
        session_id,
        customer_id,
        device_type,
        browser,
        source as traffic_source,
        landing_page,
        page_views,
        session_duration_seconds,
        ip_address,
        is_bounce,
        converted as is_converted,
        cast(session_date as timestamp) as session_at
    from source
)

select * from renamed
