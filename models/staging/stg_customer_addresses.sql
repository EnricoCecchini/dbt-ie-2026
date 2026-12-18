with source as (
    select * from {{ source('raw', 'customer_addresses') }}
),

renamed as (
    select
        address_id,
        customer_id,
        address_type,
        street_address,
        city,
        state,
        postal_code,
        country,
        is_default
    from source
)

select * from renamed
