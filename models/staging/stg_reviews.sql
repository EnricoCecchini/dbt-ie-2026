with source as (
    select * from {{ source('raw', 'reviews') }}
),

renamed as (
    select
        review_id,
        customer_id,
        product_id,
        order_id,
        rating,
        review_title,
        review_text,
        helpful_votes,
        is_verified_purchase,
        cast(review_date as date) as reviewed_on
    from source
)

select * from renamed
