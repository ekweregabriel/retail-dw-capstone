with customers as (
    select
        customer_id,
        first_name,
        last_name,
        trim(concat_ws(' ', first_name, last_name)) as full_name,
        email,
        phone,
        is_active,
        signup_date,
        created_at,
        updated_at
    from {{ ref('stg_customers') }}
),

ranked_addresses as (
    select
        customer_id,
        address_id,
        address_type,
        address_line,
        city,
        state,
        postal_code,
        country,
        is_default,
        row_number() over (
            partition by customer_id
            order by
                coalesce(is_default, false) desc,
                updated_at desc nulls last,
                address_id desc
        ) as rn
    from {{ ref('stg_addresses') }}
)

select
    c.customer_id,
    c.first_name,
    c.last_name,
    c.full_name,
    c.email,
    c.phone,
    c.is_active,
    c.signup_date,
    a.address_id as default_address_id,
    a.address_type as default_address_type,
    a.address_line as default_address_line,
    a.city as default_city,
    a.state as default_state,
    a.postal_code as default_postal_code,
    a.country as default_country,
    c.created_at,
    c.updated_at
from customers c
left join ranked_addresses a
    on c.customer_id = a.customer_id
   and a.rn = 1