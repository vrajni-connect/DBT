{{
    config(
        materialized='table',
        file_format='hudi',
        save_mode='overwrite',
        options={
            'hoodie.datasource.write.recordkey.field': 'id',  
            'hoodie.datasource.write.partitionpath.field': 'year',  
            'hoodie.table.name': 'Test_model_1', 
            'hoodie.datasource.write.table.type': 'COPY_ON_WRITE',  
            'hoodie.datasource.write.precombine.field': 'id', 
            'hoodie.datasource.hive_sync.enable': 'true',
            'hoodie.datasource.hive_sync.database': 'iceberg_database', 
            'hoodie.datasource.hive_sync.use_glue': 'true', 
            'hoodie.datasource.hive_sync.table': 'Test_model_1',
            'hoodie.datasource.hive_sync.partition_fields': 'year',
            'hoodie.datasource.hive_sync.partition_extractor_class': 'org.apache.hudi.hive.MultiPartKeysValueExtractor',
            'hoodie.datasource.hive_sync.sync_as_data_source_table': 'true',
        }
    )
}}


SELECT
    date(d) AS id,
    d AS full_date,
    CAST(EXTRACT(YEAR FROM d) AS STRING) AS year,
    EXTRACT (WEEK FROM d) AS year_week,
    EXTRACT (DAY FROM d) AS year_day,
    EXTRACT (YEAR FROM d) AS fiscal_year,
    EXTRACT (QUARTER FROM d) AS fiscal_qtr,
    EXTRACT (MONTH FROM d) AS MONTH,
    date_format(d, 'MMMM') AS month_name,
    EXTRACT (DOW FROM d) AS week_day,
    date_format(d, 'EEEE') AS day_name,
    (CASE WHEN date_format(d, 'EEEE') NOT IN ('Sunday', 'Saturday') THEN 0 ELSE 1 END) AS day_is_weekday
FROM (SELECT EXPLODE(months) AS d FROM (SELECT SEQUENCE(TO_DATE('2000-01-01'), TO_DATE('2023-01-01'), INTERVAL 1 DAY) AS months))
