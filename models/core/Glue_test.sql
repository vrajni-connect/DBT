{{ config(
    materialized='table',  
    storage_format='iceberg',
    catalog='gcp_catalog',
    database='iceberg_database',         
    file_format='parquet'
) }}

SELECT
    1 AS id,
    'Example' AS name,
    current_timestamp() AS updated_at


