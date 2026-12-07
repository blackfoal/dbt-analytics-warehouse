{% macro parse_decimal(column_name) %}
    {#-
        Turn a messy numeric string into numeric.
        Strips currency symbols and spaces, and treats a comma as the decimal
        mark ("1.234,50" and "€ 49,00" both become 49-scale numbers).
    -#}
    safe_cast(
        replace(
            regexp_replace(cast({{ column_name }} as string), r'[^0-9,]', ''),
            ',',
            '.'
        ) as numeric
    )
{% endmacro %}
