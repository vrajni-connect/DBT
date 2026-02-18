{{ config(
    materialized='table',
    catalog='glue_catalog',          
    schema='iceberg_database',            
    alias='iceberg_table',            
    storage_format='iceberg',         
    file_format='parquet'             
) }}

-- Query to create table from an existing source
SELECT * FROM {{ source('data_source', 'Test_Date_runtime') }}

