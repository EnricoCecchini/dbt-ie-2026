-- grain: one row per order, numbered within each customer
-- every order counts, whatever its status
with orders as (
    select * from {{ ref('stg_orders') }}
),

sequenced as (
    select
        order_id,
        customer_id,
        ordered_at,
        order_status,
        total_amount,
        -- order_id breaks ties between orders placed at the same time
        row_number() over (
            partition by customer_id
            order by ordered_at, order_id
        ) as customer_order_number,
        lag(ordered_at) over (
            partition by customer_id
            order by ordered_at, order_id
        ) as previous_ordered_at
    from orders
)

select
    order_id,
    customer_id,
    ordered_at,
    order_status,
    total_amount,
    customer_order_number,
    customer_order_number = 1 as is_first_order,
    previous_ordered_at,
    {{ dbt.datediff('previous_ordered_at', 'ordered_at', 'day') }}
        as days_since_previous_order
from sequenced
