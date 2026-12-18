with source as (
    select * from {{ source('raw', 'marketing_campaigns') }}
),

renamed as (
    select
        campaign_id,
        campaign_name,
        campaign_type,
        channel,
        target_audience,
        status as campaign_status,
        budget,
        expected_impressions,
        actual_impressions,
        clicks,
        conversions,
        cast(start_date as date) as started_on,
        cast(end_date as date) as ended_on
    from source
)

select * from renamed
