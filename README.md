# Analytics warehouse

A reference dbt project for a subscription product on BigQuery. It is a small, fictional warehouse — accounts, subscriptions, product events, and first-touch signups — built to show the modeling and delivery patterns, not a company's data.

Paired with [self-hosted-airflow-dbt-gke](https://github.com/blackfoal/self-hosted-airflow-dbt-gke), which is the orchestrator that runs these selectors.

## Layers

| Folder | Dataset | Materialization | What belongs here |
| --- | --- | --- | --- |
| `01-staging` | `staging` | view | Rename, cast, drop empty keys. One model per source table. |
| `02-refinement` | `refinement` | table | Business rules. Region, plan, channel, the event allow-list, one signup per account. |
| `03-core` | `core` | table | Stable contracts. Dimensions, the subscription fact, the daily activity fact. |
| `04-marts` | `mart` | table | A question per model, tagged by how often it needs to refresh. |
| `05-activation` | `activation` | table | Narrow table shaped for reverse ETL. |
| `A-adhoc` | `adhoc` | view | Scratch. Tagged `excluded_from_cicd`, so CI and CD never build it. |

In production each layer is its own dataset. In development and CI the dataset name is prefixed (`analytics_dev_staging`, `ci_pr_12_staging`), so a branch cannot write over production. That switch is `macros/generate_schema_name.sql`.

## What a row means

- `dim_accounts` — one account.
- `fact_subscriptions` — one subscription, with `is_live` for the current one and MRR in major units (cents are converted in staging).
- `fact_account_activity` — one account per day. Incremental, partitioned by day, and reprocessed for the last few days so late events correct the window.
- `mart_account_360` — the morning account page: plan, MRR, channel, activation, recent events.
- `mart_activation` — did the account hit `project_created` within 14 days.
- `mart_weekly_retention` — cohort week by weeks-since-start.
- `mart_product_health` — one row for the recent activity window. Its own schedule, because the window is wider.
- `act_account_sync` — the columns a reverse-ETL tool should send.

## Seeds, snapshots, tests

Seeds are reference data, not facts: `plan_catalogue`, `country_groups`, `channel_map`.

`snap_accounts` and `snap_subscriptions` are timestamp snapshots, tagged `snapshot_morning`, so the morning job is what captures history.

Tests are column tests on the contracts, plus two singular tests: MRR must not be negative (error), and a subscription whose plan is missing from the catalogue warns instead of failing the build.

## Selectors

`selectors.yml` is the contract with the orchestrator.

| Selector | Run it when |
| --- | --- |
| `daily_core` | Rebuilding warehouse tables and morning snapshots. Views are excluded. |
| `dashboards_intraday` | The light marts. |
| `dashboards_morning` | Intraday marts plus the heavier morning marts. |
| `dashboards_weekly` | The retention mart. |
| `product_health` | The health mart, on its own schedule. |
| `activation_sync` | After the mart that feeds the reverse-ETL table. |

```bash
dbt build --selector daily_core
dbt build --selector dashboards_morning
dbt source freshness
```

## CI/CD

Cheap checks on every pull request, a paid build only when someone asks for it, and production deploys only what changed. The workflows, the `state:modified` selection, the `ci_pr_<number>` datasets, and the runner image are documented in [`.github/workflows/README.md`](.github/workflows/README.md).

## Run it locally

```bash
export GCP_PROJECT=your-project
export GCP_REGION=europe-west3
export DBT_DATASET=analytics_dev
export DBT_PROFILES_DIR=./profiles
pip install -r requirements.txt
dbt deps
dbt build
```

Point the sources in `models/sources.yml` at your landed datasets (`raw_app`, `raw_billing`, `raw_marketing`), or replace them. The project compiles against those source names and does not ship data.
