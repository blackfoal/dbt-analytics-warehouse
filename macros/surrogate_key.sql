{% macro surrogate_key(field_list) %}
    {#-
        Stable integer key from a list of columns. Nulls become empty strings
        so a missing field still produces a key instead of null.
    -#}
    farm_fingerprint(
        concat(
            {%- for field in field_list -%}
                coalesce(cast({{ field }} as string), '')
                {%- if not loop.last -%}, '-', {%- endif -%}
            {%- endfor -%}
        )
    )
{% endmacro %}
