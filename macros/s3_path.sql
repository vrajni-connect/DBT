{% macro get_s3_path() %}
    s3://{{ env_var('S3_BUCKET', 'aws-dbt-demo/tabular') }}/{{ target.schema }}/{{ this.alias }}
{% endmacro %}
