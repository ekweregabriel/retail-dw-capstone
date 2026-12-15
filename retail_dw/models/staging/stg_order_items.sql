select *
from {{ source('staging', 'order_items') }}