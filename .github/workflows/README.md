# CI/CD

Two gates protect `main`, and they cost different things.

| Workflow | Trigger | Required to merge | What it does |
| --- | --- | --- | --- |
| `commit_checks.yml` | every non-draft pull request | `commit-checks` | `dbt deps` and `dbt compile` against the production manifest. No build, no test, no table scan. |
| `dbt_ci.yml` | manual | `dbt-ci` | Builds the changed models in `ci_pr_<number>_*` and runs their tests. |
| `pr_commands.yml` | comment `/run-ci` | no | Dispatches `dbt CI` for that pull request. |
| `drop_ci_schema.yml` | pull request closed | no | Drops that pull request's `ci_pr_<number>_*` datasets. |
| `dbt_cd.yml` | push to `main` | no | Production build of what changed, then the runner image. |
| `dbt_image_redeploy.yml` | manual | no | New runner image only. No warehouse build. |

`commit-checks` is a normal pull-request check. `dbt-ci` is a commit status written by the workflow, because a `workflow_dispatch` check is not part of the pull request rollup and cannot satisfy a required check on its own.

## What "changed" means

CI and CD both select with:

```text
state:modified.body+
state:modified.configs+
state:modified.relation+
state:modified.macros+
state:modified.contract+
state:new+
state:modified.persisted_descriptions
```

A logic change builds the model and its downstream. A description-only change rebuilds the models that carry the text, which is what writes the description onto the BigQuery column. `--defer --favor-state` points unmodified parents at production. `tag:excluded_from_cicd` (the `A-adhoc` folder) is left out.

CI also clones modified incremental models into the throwaway dataset first. That clone is `continue-on-error`: it saves a full refresh when it works, and a failure still lets the build run.

## Where the rows land

`generate_schema_name` writes a custom schema on its own only when `DBT_DEP_ENV=prod` or the target is `prod`. Everywhere else it prefixes `target.schema`.

| Run | Target schema | A `+schema: staging` model lands in |
| --- | --- | --- |
| Production | `analytics` | `staging` |
| Pull request 12 | `ci_pr_12` | `ci_pr_12_staging` |
| Local dev | `analytics_dev` | `analytics_dev_staging` |

Closing pull request 10 drops datasets whose name starts with `ci_pr_10`. The match is the exact number, so pull request 100 is left alone.

## Production state

`manifest.json` lives in the artifact bucket, not in git. CD uploads the new manifest **before** `dbt build`, and uploads `run_results.json` only after the build succeeds. A failed deploy can therefore move the manifest the next `state:modified` comparison uses. If a deploy fails halfway, check which of the two objects the bucket has before deciding to re-run CD or the image-redeploy workflow.

The runner image is a cache of the compiled project. Airflow dbt tasks pull `dbt-project:latest` and do not recompile. The image and the warehouse tables are two different rollbacks: an image rollback is a previous SHA tag, a warehouse rollback is a decision about the tables.

## GitHub configuration

Repository variables:

- `GCP_PROJECT`
- `GCP_REGION`
- `DBT_ARTIFACT_BUCKET`

Repository secrets:

- `WIF_PROVIDER`
- `DBT_CI_SA` — compile, pull-request build, schema cleanup
- `DBT_CD_SA` — production build and image push

Branch protection on `main` requires the contexts `commit-checks` and `dbt-ci`.
