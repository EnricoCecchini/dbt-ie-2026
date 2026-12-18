-- grain: one row per order that has items
with order_items as (
    select * from {{ ref('stg_order_items') }}
)

select
    order_id,
    count(*) as order_item_count,
    sum(quantity) as total_quantity,
    sum(quantity * unit_price) as gross_item_revenue,
    -- discount_amount is per unit in the source
    sum(quantity * discount_amount) as total_item_discount_amount,
    sum(total_price) as net_item_revenue
from order_items
group by order_id
