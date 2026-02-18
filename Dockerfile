FROM ghcr.io/dbt-labs/dbt-core:1.8.1 AS dbt_deps
# Install required Python packages
RUN pip install dbt-core "dbt-spark" dbt-spark[PyHive] boto3 pandas pyarrow pyyaml

# Base image configuration
FROM dbt_deps
ARG project_version='1.0.0'
ARG python_install_dir=/usr/local/lib/python3.11/site-packages/dbt/clients/
ENV PROJECT_VERSION=$project_version
ENV DBT_PROFILES_DIR='/dbt_demo/'
ENV DO_NOT_TRACK=1
RUN apt update && apt install -y netcat

# Specify required JAR packages for Spark
ENV SPARK_JARS_PACKAGES="org.apache.hudi:hudi-spark3.4-bundle_2.12:0.14.0,\
org.apache.hadoop:hadoop-aws:3.3.4,\
com.amazonaws:aws-java-sdk-bundle:1.12.367"

# Configure PySpark to include JARs at runtime
ENV PYSPARK_SUBMIT_ARGS="--packages $SPARK_JARS_PACKAGES pyspark-shell"
ENV SPARK_HADOOP_FS_S3A_IMPL=org.apache.hadoop.fs.s3a.S3AFileSystem
ENV SPARK_HADOOP_FS_S3A_ENDPOINT=s3.amazonaws.com

# Set up necessary folders and files
RUN mkdir -p /dbt_demo/models/core
WORKDIR /dbt_demo
COPY profiles.yml .
COPY dbt_project.yml .
COPY models /dbt_demo/models

# Run dbt dependencies installation
RUN dbt deps

# Set logging and target paths for DBT
ENV DBT_LOG_PATH='logs'
ENV DBT_TARGET_PATH='target'

ENTRYPOINT ["/bin/bash", "-c"]
