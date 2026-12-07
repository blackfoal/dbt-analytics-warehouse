# dbt runner image. CI compiles the project before this image is built, so the
# image that lands in Artifact Registry already contains dbt_packages/ and
# target/ (manifest + partial parse). Airflow pulls the image and does not
# recompile. Build for linux/amd64.
FROM python:3.12-slim

WORKDIR /dbt/project

COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

COPY . .

ENV DBT_PROFILES_DIR=/dbt/project/profiles
ENTRYPOINT ["dbt"]
