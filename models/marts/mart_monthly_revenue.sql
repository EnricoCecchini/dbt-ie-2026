{{ config(materialized='table') }}

-- grain: one row per calendar month
with orders as (
    select
        *,
        cast({{ dbt.date_trunc('month', 'ordered_at') }} as date)
            as order_month
    from {{ ref('int_orders_enriched') }}
)

select
    order_month,
    count(*) as order_count,
    sum(case when is_revenue_order then 1 else 0 end) as revenue_order_count,
    sum(total_amount) as gross_revenue,
    sum(case when is_completed_order then total_amount else 0 end)
        as completed_revenue,
    sum(
        case
            when is_cancelled_order or is_refunded_order then total_amount
            else 0
        end
    ) as cancelled_or_refunded_revenue,
    avg(case when is_revenue_order then total_amount end)
        as average_order_value
from orders
group by order_month
