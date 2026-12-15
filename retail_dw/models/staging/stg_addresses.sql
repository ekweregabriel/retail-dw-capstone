select *
from {{ source('staging', 'addresses') }}