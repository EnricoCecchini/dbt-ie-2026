-- grain: one row per order with shipping information
with orders as (
    select * from {{ ref('stg_orders') }}
),

shipping as (
    select * from {{ ref('stg_shipping') }}
)

select
    shipping.order_id,
    shipping.carrier,
    shipping.shipping_method,
    shipping.shipping_status,
    shipping.shipped_on,
    shipping.estimated_delivery_on,
    shipping.delivered_on,
    {{ dbt.datediff('orders.ordered_at', 'shipping.shipped_on', 'day') }}
        as days_to_ship,
    -- negative when the order arrived early
    {{ dbt.datediff(
        'shipping.estimated_delivery_on', 'shipping.delivered_on', 'day'
    ) }} as days_late,
    -- null until there is a delivery date
    shipping.delivered_on > shipping.estimated_delivery_on as is_late,
    case
        when shipping.shipped_on is null then 'not_shipped'
        when shipping.delivered_on is null then 'unknown'
        when shipping.delivered_on > shipping.estimated_delivery_on then 'late'
        when shipping.delivered_on < shipping.estimated_delivery_on then 'early'
        else 'on_time'
    end as shipping_performance_bucket
from shipping
inner join orders on shipping.order_id = orders.order_id
