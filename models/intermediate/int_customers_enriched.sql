-- grain: one row per customer
with customers as (
    select * from {{ ref('stg_customers') }}
),

segments as (
    select * from {{ ref('segments') }}
)

select
    customers.customer_id,
    customers.first_name,
    customers.last_name,
    customers.first_name || ' ' || customers.last_name as full_name,
    customers.email,
    {{ dbt.split_part('customers.email', "'@'", 2) }} as email_domain,
    customers.country,
    customers.customer_segment,
    segments.segment_id,
    customers.is_active,
    customers.registered_on
from customers
-- left join: keep customers whose segment is missing from the seed
left join segments
    on customers.customer_segment = segments.customer_segment
