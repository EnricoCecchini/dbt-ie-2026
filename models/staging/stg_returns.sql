with source as (
    select * from {{ source('raw', 'returns') }}
),

renamed as (
    select
        return_id,
        order_id,
        order_item_id,
        product_id,
        customer_id,
        return_reason,
        return_status,
        return_quantity,
        refund_amount,
        processing_fee,
        cast(return_date as date) as returned_on
    from source
)

select * from renamed
