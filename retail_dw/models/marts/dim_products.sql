select
    p.product_id,
    p.sku,
    p.product_name,
    p.category_id,
    c.category_name,
    c.description as category_description,
    p.unit_price,
    p.cost_price,
    (p.unit_price - p.cost_price) as unit_margin,
    p.is_active,
    p.created_at,
    p.updated_at
from {{ ref('stg_products') }} p
left join {{ ref('stg_categories') }} c
    on p.category_id = c.category_id