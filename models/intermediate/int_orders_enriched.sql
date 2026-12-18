-- grain: one row per order
with orders as (
    select * from {{ ref('int_orders_with_items') }}
),

shipping as (
    select * from {{ ref('int_order_shipping_status') }}
),

payments as (
    select * from {{ ref('int_payments_by_order') }}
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
    orders.has_order_items,
    orders.order_item_count,
    orders.total_quantity,
    orders.gross_item_revenue,
    orders.total_item_discount_amount,
    orders.net_item_revenue,
    shipping.carrier,
    shipping.shipping_method,
    shipping.shipping_status,
    shipping.shipped_on,
    shipping.estimated_delivery_on,
    shipping.delivered_on,
    shipping.days_to_ship,
    shipping.days_late,
    shipping.is_late,
    coalesce(shipping.shipping_performance_bucket, 'not_shipped')
        as shipping_performance_bucket,
    coalesce(payments.payment_count, 0) as payment_count,
    coalesce(payments.total_paid_amount, 0) as total_paid_amount,
    coalesce(payments.payment_status_summary, 'unpaid')
        as payment_status_summary,
    coalesce(payments.payment_status_summary = 'paid', false) as is_paid,
    orders.order_status = 'completed' as is_completed_order,
    orders.order_status = 'cancelled' as is_cancelled_order,
    orders.order_status = 'refunded' as is_refunded_order,
    -- pending, cancelled and refunded orders carry a total of 0
    orders.order_status in ('completed', 'shipped') as is_revenue_order
from orders
-- left joins: not every order has been shipped or paid
left join shipping on orders.order_id = shipping.order_id
left join payments on orders.order_id = payments.order_id
