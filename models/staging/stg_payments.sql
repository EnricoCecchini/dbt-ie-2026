with source as (
    select * from {{ source('raw', 'payments') }}
),

renamed as (
    select
        payment_id,
        order_id,
        customer_id,
        transaction_id,
        status as payment_status,
        payment_method,
        payment_processor,
        card_last_four,
        currency,
        amount as payment_amount,
        cast(payment_date as timestamp) as paid_at
    from source
)

select * from renamed
