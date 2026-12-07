{% macro cents_to_amount(column_name) %}
    safe_cast({{ column_name }} as numeric) / 100
{% endmacro %}
