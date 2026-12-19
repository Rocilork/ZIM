{% macro external_location(relation, config) %}
  {% set tags = config.get('tags', []) %}
  {% if 'staging' in tags %}
    {% set bucket = 'staging' %}
  {% elif 'mart' in tags %}
    {% set bucket = 'mart' %}
  {% else %}
    {{ exceptions.raise_compiler_error(
        'External dbt model must have either the staging or mart tag.'
    ) }}
  {% endif %}
  {% set snapshot = var('source_ingested_on') %}
  {% set slug = var('dataset_slug', 'seoul_bike') %}
  {{ return('s3://' ~ bucket ~ '/' ~ slug ~ '/source_ingested_on='
      ~ snapshot ~ '/' ~ relation.identifier ~ '.parquet') }}
{% endmacro %}
