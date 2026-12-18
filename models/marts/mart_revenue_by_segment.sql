{{ config(materialized='table') }}

-- grain: one row per customer segment and calendar month
with orders as (
    select
        *,
        cast({{ dbt.date_trunc('month', 'ordered_at') }} as date)
            as order_month
    from {{ ref('mart_orders') }}
),

customers as (
    select * from {{ ref('dim_customers') }}
)

select
    customers.customer_segment,
    orders.order_month,
    count(*) as order_count,
    sum(case when orders.is_revenue_order then 1 else 0 end)
        as revenue_order_count,
    sum(orders.total_amount) as revenue,
    avg(case when orders.is_revenue_order then orders.total_amount end)
        as average_order_value
from orders
left join customers on orders.customer_id = customers.customer_id
group by customers.customer_segment, orders.order_month
