with source as (
    select * from {{ source('raw', 'inventory') }}
),

renamed as (
    select
        -- one row per product and warehouse
        product_id,
        supplier_id,
        warehouse,
        current_stock,
        reorder_point,
        max_stock,
        cast(last_updated as date) as last_updated_on
    from source
)

select * from renamed
