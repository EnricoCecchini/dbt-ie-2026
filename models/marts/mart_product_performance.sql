{{ config(materialized='table') }}

-- grain: one row per product, including those never sold
-- item_revenue comes from order items and does not match order totals
with products as (
    select * from {{ ref('dim_products') }}
),

sales as (
    select
        product_id,
        count(distinct order_id) as order_count,
        sum(quantity) as units_sold,
        sum(total_price) as item_revenue
    from {{ ref('stg_order_items') }}
    group by product_id
)

select
    products.product_id,
    products.product_name,
    products.category_name,
    products.supplier_name,
    products.product_status,
    coalesce(sales.order_count, 0) as order_count,
    coalesce(sales.units_sold, 0) as units_sold,
    coalesce(sales.item_revenue, 0) as item_revenue
from products
left join sales on products.product_id = sales.product_id
