-- grain: one row per order with at least one payment
with payments as (
    select
        *,
        payment_status = 'completed' as is_successful,
        row_number() over (
            partition by order_id
            order by payment_amount desc, payment_id asc
        ) as payment_rank
    from {{ ref('stg_payments') }}
),

summary as (
    select
        order_id,
        count(*) as payment_count,
        sum(case when is_successful then 1 else 0 end)
            as successful_payment_count,
        sum(case when is_successful then payment_amount else 0 end)
            as total_paid_amount,
        -- the method of the largest payment
        max(case when payment_rank = 1 then payment_method end)
            as primary_payment_method
    from payments
    group by order_id
)

select
    order_id,
    payment_count,
    successful_payment_count,
    total_paid_amount,
    primary_payment_method,
    successful_payment_count > 0 as has_successful_payment,
    case
        when successful_payment_count = payment_count then 'paid'
        when successful_payment_count > 0 then 'partially_paid'
        else 'payment_issue'
    end as payment_status_summary
from summary
