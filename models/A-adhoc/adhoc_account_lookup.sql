-- Scratch model. Tagged excluded_from_cicd, so CI and CD never build it.
select
    account_id,
    account_name,
    region
from {{ ref('dim_accounts') }}
