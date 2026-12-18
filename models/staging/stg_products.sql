with source as (
    select * from {{ source('raw', 'products') }}
),

renamed as (
    select
        product_id,
        category_id,
        supplier_id,
        product_name,
        description as product_description,
        sku,
        barcode,
        status as product_status,
        price,
        cost,
        weight_kg,
        dimensions_cm,
        is_featured,
        cast(created_date as date) as created_on
    from source
)

select * from renamed
