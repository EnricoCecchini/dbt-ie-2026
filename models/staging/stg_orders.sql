with source as (
    select * from {{ source('raw', 'orders') }}
),

renamed as (
    select
        order_id,
        customer_id,
        shipping_address_id,
        billing_address_id,
        status as order_status,
        payment_method,
        currency,
        coupon_code,
        subtotal,
        tax_amount,
        shipping_cost,
        discount_amount,
        total_amount,
        cast(order_date as timestamp) as ordered_at
    from source
)

select * from renamed
