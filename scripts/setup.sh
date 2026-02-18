#!/bin/bash

# Setup script for end-to-end DBT environment

# Exit on any error
set -e

echo "Updating system and installing prerequisites..."
sudo apt-get update
sudo apt-get install -y wget curl unzip python3 python3-venv openjdk-11-jdk

# Step 1: Set up Python virtual environment
echo "Setting up Python virtual environment..."
python3 -m venv dbt-env
source dbt-env/bin/activate
pip install --upgrade pip
pip install dbt-core dbt-spark 'dbt-spark[PyHive]'

# Step 2: Install and configure Apache Spark
echo "Installing Apache Spark..."
wget https://dlcdn.apache.org/spark/spark-3.4.4/spark-3.4.4-bin-hadoop3.tgz
tar -xvf spark-3.4.4-bin-hadoop3.tgz
SPARK_HOME=$(pwd)/spark-3.4.4-bin-hadoop3
export PATH=$SPARK_HOME/bin:$SPARK_HOME/sbin:$PATH

# Download necessary JARs
echo "Downloading necessary JARs..."
wget -P $SPARK_HOME/jars https://repo1.maven.org/maven2/org/apache/hadoop/hadoop-aws/3.3.4/hadoop-aws-3.3.4.jar
wget -P $SPARK_HOME/jars https://repo1.maven.org/maven2/com/amazonaws/aws-java-sdk-bundle/1.11.900/aws-java-sdk-bundle-1.11.900.jar
wget -P $SPARK_HOME/jars https://repo1.maven.org/maven2/org/apache/hudi/hudi-spark3.4-bundle_2.12/0.14.0/hudi-spark3.4-bundle_2.12-0.14.0.jar
wget -P $SPARK_HOME/jars https://repo1.maven.org/maven2/org/apache/iceberg/iceberg-spark-runtime-3.4_2.12/1.4.0/iceberg-spark-runtime-3.4_2.12-1.4.0.jar
wget -P $SPARK_HOME/jars https://storage.googleapis.com/hadoop-lib/gcs/gcs-connector-hadoop3-latest.jar

# Step 3: Install and configure AWS CLI
echo "Installing AWS CLI..."
curl "https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip" -o "awscliv2.zip"
unzip awscliv2.zip
sudo ./aws/install
aws --version

echo "Configuring AWS CLI..."
aws configure

# Step 4: Configure Spark with required settings
echo "Configuring Spark with required settings..."
SPARK_CONF_DIR=$SPARK_HOME/conf
cat <<EOF > $SPARK_CONF_DIR/spark-defaults.conf
# AWS S3 Configurations
spark.hadoop.fs.s3a.aws.credentials.provider=com.amazonaws.auth.DefaultAWSCredentialsProviderChain
spark.hadoop.fs.s3a.endpoint=s3.amazonaws.com
spark.hadoop.fs.s3a.path.style.access=true
spark.hadoop.fs.s3a.impl=org.apache.hadoop.fs.s3a.S3AFileSystem
hoodie.datasource.hive_sync.enable=true
hoodie.datasource.hive_sync.use_glue=true
spark.sql.hive.thriftServer.singleSession=true
spark.sql.catalogImplementation=hive
spark.sql.catalog.hive.metastore=glue

# Hudi Configurations
spark.serializer=org.apache.spark.serializer.KryoSerializer
spark.sql.hive.convertMetastoreParquet=false
spark.sql.extensions=org.apache.spark.sql.hudi.HoodieSparkSessionExtension
spark.sql.catalog.spark_catalog=org.apache.spark.sql.hudi.catalog.HoodieCatalog
hoodie.datasource.hive_sync.partition_extractor_class=org.apache.hudi.hive.MultiPartKeysValueExtractor
hoodie.datasource.write.keygenerator.class=org.apache.hudi.keygen.NonpartitionedKeyGenerator
hoodie.datasource.write.table.type=COPY_ON_WRITE

# GCP Configurations
spark.hadoop.fs.gs.auth.service.account.enable=true
spark.hadoop.fs.gs.auth.service.account.json.keyfile=/path/to/your-service-account.json
spark.hadoop.google.cloud.auth.service.account.enable=true
spark.eventLog.enabled=true
spark.eventLog.dir=gs://your-bucket/logs/
spark.sql.warehouse.dir=gs://your-bucket/warehouse/

# Iceberg Configurations
spark.sql.catalog.gcp_catalog=org.apache.iceberg.spark.SparkCatalog
spark.sql.catalog.gcp_catalog.type=hadoop
spark.sql.catalog.gcp_catalog.warehouse=gs://your-bucket/Migration/
spark.sql.catalog.gcp_catalog.hadoop.fs.gs.impl=com.google.cloud.hadoop.fs.gcs.GoogleHadoopFileSystem
EOF

# Step 5: Start Spark Thrift Server
echo "Starting Spark Thrift Server..."
$SPARK_HOME/sbin/start-thriftserver.sh --properties-file $SPARK_CONF_DIR/spark-defaults.conf

# Step 6: Configure DBT profiles
echo "Configuring DBT profiles..."
mkdir -p ~/.dbt
cat <<EOF > ~/.dbt/profiles.yml
dbt_demo:
  target: dev
  outputs:
    dev:
      type: spark
      method: thrift
      threads: 2
      schema: default
      database: default
      port: 10000
      host: localhost

    gcp_iceberg:
      type: spark
      method: thrift
      threads: 2
      schema: iceberg_database
      database: iceberg_database
      port: 10000
      host: localhost
      storage_format: iceberg
      catalog: gcp_catalog
EOF

echo "DBT environment setup is complete. To run DBT models, use 'dbt run' or 'dbt debug' to check connectivity."
