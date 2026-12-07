-- Ad hoc query. Analyses are not built by dbt build.
select
    region,
    sum(mrr) as mrr,
    count(distinct account_id) as accounts
from {{ ref('mart_account_360') }}
group by 1
order by mrr desc
