with source as (
    select * from {{ source('raw', 'categories') }}
),

renamed as (
    select
        category_id,
        parent_category_id,
        category_name,
        description as category_description,
        is_active
    from source
)

select * from renamed
