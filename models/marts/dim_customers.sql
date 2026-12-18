{{ config(materialized='table') }}

-- grain: one row per customer, including those who never ordered
with customers as (
    select * from {{ ref('int_customers_enriched') }}
),

order_history as (
    select
        customer_id,
        cast(min(ordered_at) as date) as first_order_date,
        cast(max(ordered_at) as date) as last_order_date,
        count(*) as total_orders,
        sum(case when is_completed_order then 1 else 0 end)
            as completed_orders,
        sum(case when is_completed_order then total_amount else 0 end)
            as total_spent,
        avg(case when is_completed_order then total_amount end)
            as average_order_value
    from {{ ref('int_orders_enriched') }}
    group by customer_id
)

select
    customers.customer_id,
    customers.full_name,
    customers.email,
    customers.email_domain,
    customers.country,
    customers.customer_segment,
    customers.segment_id,
    customers.is_active,
    customers.registered_on,
    order_history.first_order_date,
    order_history.last_order_date,
    order_history.average_order_value,
    coalesce(order_history.total_orders, 0) as total_orders,
    coalesce(order_history.completed_orders, 0) as completed_orders,
    coalesce(order_history.total_spent, 0) as total_spent,
    coalesce(order_history.total_orders, 0) > 1 as is_repeat_customer
from customers
left join order_history
    on customers.customer_id = order_history.customer_id
