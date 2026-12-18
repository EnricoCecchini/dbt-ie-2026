-- grain: one row per order
with orders as (
    select * from {{ ref('stg_orders') }}
),

items as (
    select * from {{ ref('int_order_items_summary') }}
)

select
    orders.order_id,
    orders.customer_id,
    orders.ordered_at,
    orders.order_status,
    orders.payment_method,
    orders.currency,
    orders.subtotal,
    orders.tax_amount,
    orders.shipping_cost,
    orders.discount_amount,
    orders.total_amount,
    items.order_id is not null as has_order_items,
    coalesce(items.order_item_count, 0) as order_item_count,
    coalesce(items.total_quantity, 0) as total_quantity,
    coalesce(items.gross_item_revenue, 0) as gross_item_revenue,
    coalesce(items.total_item_discount_amount, 0) as total_item_discount_amount,
    coalesce(items.net_item_revenue, 0) as net_item_revenue
from orders
-- left join: pending, cancelled and refunded orders have no items
left join items on orders.order_id = items.order_id
