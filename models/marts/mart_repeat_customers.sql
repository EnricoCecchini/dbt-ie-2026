{{ config(materialized='table') }}

-- grain: one row per customer with more than one order
-- the first order has no previous one, so its null gap is ignored
select
    customer_id,
    cast(max(ordered_at) as date) as last_order_date,
    count(*) as total_orders,
    avg(days_since_previous_order) as avg_days_between_orders,
    min(days_since_previous_order) as min_days_between_orders,
    max(days_since_previous_order) as max_days_between_orders
from {{ ref('int_customer_order_sequence') }}
group by customer_id
having count(*) > 1
