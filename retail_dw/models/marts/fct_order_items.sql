select
    oi.order_item_id,
    oi.order_id,
    o.customer_id,
    o.order_date,
    o.status as order_status,
    oi.product_id,
    oi.quantity,
    oi.unit_price,
    coalesce(oi.discount_pct, 0) as discount_pct,
    (oi.quantity * oi.unit_price) as gross_line_amount,
    round(
        (oi.quantity * oi.unit_price) * (
            1 - case
                when coalesce(oi.discount_pct, 0) > 1 then oi.discount_pct / 100.0
                else coalesce(oi.discount_pct, 0)
            end
        ),
        2
    ) as net_line_amount,
    (oi.quantity * coalesce(p.cost_price, 0)) as line_cost_amount,
    oi.created_at,
    oi.updated_at
from {{ ref('stg_order_items') }} oi
left join {{ ref('stg_orders') }} o
    on oi.order_id = o.order_id
left join {{ ref('stg_products') }} p
    on oi.product_id = p.product_id