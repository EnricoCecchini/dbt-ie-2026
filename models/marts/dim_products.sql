{{ config(materialized='table') }}

-- grain: one row per product
with products as (
    select * from {{ ref('stg_products') }}
),

categories as (
    select * from {{ ref('stg_categories') }}
),

suppliers as (
    select * from {{ ref('stg_suppliers') }}
)

select
    products.product_id,
    products.product_name,
    products.sku,
    products.product_status,
    products.category_id,
    categories.category_name,
    parent_categories.category_name as parent_category_name,
    products.supplier_id,
    suppliers.supplier_name,
    suppliers.country as supplier_country,
    products.price,
    products.cost,
    products.is_featured,
    products.created_on,
    products.price - products.cost as unit_margin
from products
left join categories
    on products.category_id = categories.category_id
left join categories as parent_categories
    on categories.parent_category_id = parent_categories.category_id
left join suppliers
    on products.supplier_id = suppliers.supplier_id
