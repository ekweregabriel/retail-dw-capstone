select *
from {{ source('staging', 'categories') }}