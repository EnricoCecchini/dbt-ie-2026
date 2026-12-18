with source as (
    select * from {{ source('raw', 'shipping') }}
),

renamed as (
    select
        order_id,
        tracking_number,
        carrier,
        shipping_method,
        shipping_status,
        shipping_cost,
        weight_kg,
        cast(ship_date as date) as shipped_on,
        cast(estimated_delivery as date) as estimated_delivery_on,
        cast(actual_delivery as date) as delivered_on
    from source
)

select * from renamed
