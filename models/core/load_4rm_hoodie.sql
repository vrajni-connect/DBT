{{ config(
    materialized='table',
    alias='load_4rm_hoodie2',
    storage_format='iceberg',
    catalog='glue_catalog',
    file_format='parquet',
    external='gs://aws-gcp-dbt-demo/warehouse/'
) }}

{# CREATE OR REPLACE TABLE {{ this }}
USING ICEBERG
AS #}
SELECT * FROM {{ source('data_source', 'Test_model_1') }}
