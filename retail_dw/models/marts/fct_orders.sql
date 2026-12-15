with orders as (
    select
        order_id,
        customer_id,
        shipping_address_id,
        status as order_status,
        order_date,
        total_amount,
        created_at,
        updated_at
    from {{ ref('stg_orders') }}
),

item_totals as (
    select
        order_id,
        count(*) as line_item_count,
        sum(quantity) as total_units
    from {{ ref('stg_order_items') }}
    group by order_id
),

payment_rollup as (
    select
        order_id,
        sum(amount) as total_paid_amount,
        count(*) as payment_count,
        max(paid_at) as last_paid_at
    from {{ ref('stg_payments') }}
    group by order_id
),

latest_payment as (
    select
        order_id,
        payment_method,
        payment_status,
        transaction_ref,
        row_number() over (
            partition by order_id
            order by
                paid_at desc nulls last,
                updated_at desc nulls last,
                payment_id desc
        ) as rn
    from {{ ref('stg_payments') }}
)

select
    o.order_id,
    o.customer_id,
    o.shipping_address_id,
    o.order_status,
    o.order_date,
    o.total_amount,
    coalesce(it.line_item_count, 0) as line_item_count,
    coalesce(it.total_units, 0) as total_units,
    coalesce(pr.total_paid_amount, 0) as total_paid_amount,
    coalesce(pr.payment_count, 0) as payment_count,
    pr.last_paid_at,
    lp.payment_method as latest_payment_method,
    lp.payment_status as latest_payment_status,
    lp.transaction_ref as latest_transaction_ref,
    o.created_at,
    o.updated_at
from orders o
left join item_totals it
    on o.order_id = it.order_id
left join payment_rollup pr
    on o.order_id = pr.order_id
left join latest_payment lp
    on o.order_id = lp.order_id
   and lp.rn = 1