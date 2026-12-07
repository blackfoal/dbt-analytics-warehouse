{% macro generate_schema_name(custom_schema_name, node) -%}

    {%- set default_schema = target.schema -%}

    {%- if custom_schema_name is none -%}

        {{ default_schema }}

    {#- Production writes each layer to its own dataset: staging, core, mart. -#}
    {%- elif env_var('DBT_DEP_ENV', '') == 'prod' or target.name == 'prod' -%}

        {{ custom_schema_name | trim }}

    {#- Dev and CI prefix the layer, so ci_pr_12 + staging => ci_pr_12_staging. -#}
    {%- else -%}

        {{ default_schema }}_{{ custom_schema_name | trim }}

    {%- endif -%}

{%- endmacro %}
