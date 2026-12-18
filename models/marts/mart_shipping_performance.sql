{{ config(materialized='table') }}

-- grain: one row per carrier and shipping method
with shipments as (
    select * from {{ ref('int_order_shipping_status') }}
),

summary as (
    select
        carrier,
        shipping_method,
        count(*) as total_shipments,
        count(delivered_on) as delivered_count,
        -- early deliveries count as on time
        sum(case when not is_late then 1 else 0 end) as on_time_count,
        sum(case when is_late then 1 else 0 end) as late_count,
        avg(days_to_ship) as avg_days_to_ship,
        avg(case when is_late then days_late end) as avg_days_late
    from shipments
    group by carrier, shipping_method
)

select
    carrier,
    shipping_method,
    total_shipments,
    delivered_count,
    on_time_count,
    late_count,
    avg_days_to_ship,
    avg_days_late,
    -- share of delivered shipments; null when nothing was delivered
    100.0 * on_time_count / nullif(delivered_count, 0) as on_time_rate_pct
from summary
