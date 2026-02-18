# Setting Up Thrift Server for DBT Execution: Read from AWS S3 and Write to GCP GCS Bucket

This guide outlines the steps to set up a Thrift server for DBT execution. The configuration will enable the server to read data from AWS S3 and write output to a Google Cloud Storage (GCS) bucket.

---

### USE SETUP.SH FROM SCRIPTS FOLDER AND SETUP DBT ENV IN ONE GO, IF YOU WANT TO DO IT MANUALLY ONE-BY-ONE THEN FOLLOW BELOW INSTRUCTIONS.

## Prerequisites

- **Docker**: Installed on your machine.
- **Kubernetes**: Basic familiarity (optional for local setups).
- **AWS Credentials**: For accessing S3 buckets.
- **Google Cloud Service Account Key**: For accessing GCS buckets.
- **OpenJDK (Java 11)**: Installed.
- **DBT Core**: Installed for running models.

---

## Step 1: Set Up a Python Virtual Environment for DBT

1. **Create a Virtual Environment**:
   ```bash
   python -m venv dbt-env
   ```

2. **Activate the Virtual Environment**:
   ```bash
   source dbt-env/bin/activate
   ```

3. **Install DBT Core and Spark Support**:
   ```bash
   pip install dbt-core
   pip install dbt-spark
   pip install 'dbt-spark[PyHive]'  # For Spark integration
   ```

---

## Step 2: Install and Configure Apache Spark

1. **Download and Extract Spark**:
   ```bash
   wget https://dlcdn.apache.org/spark/spark-3.4.4/spark-3.4.4-bin-hadoop3.tgz
   tar -xvf spark-3.4.4-bin-hadoop3.tgz
   cd spark-3.4.4-bin-hadoop3
   ```

2. **Install Java Development Kit**:
   ```bash
   apt-get update
   apt install openjdk-11-jdk
   ```

3. **Download Necessary JARs**:
   - **AWS SDK and Hadoop AWS Connector**:
     ```bash
     wget https://repo1.maven.org/maven2/org/apache/hadoop/hadoop-aws/3.3.4/hadoop-aws-3.3.4.jar
     wget https://repo1.maven.org/maven2/com/amazonaws/aws-java-sdk-bundle/1.11.900/aws-java-sdk-bundle-1.11.900.jar
     ```
   - **Hudi Spark Bundle**:
     ```bash
     wget https://repo1.maven.org/maven2/org/apache/hudi/hudi-spark3.4-bundle_2.12/0.14.0/hudi-spark3.4-bundle_2.12-0.14.0.jar
     ```
   - **Iceberg Spark Bundle**:
     ```bash
     wget https://repo1.maven.org/maven2/org/apache/iceberg/iceberg-spark-runtime-3.4_2.12/1.4.0/iceberg-spark-runtime-3.4_2.12-1.4.0.jar
     ```
   - **GCP Connector**:
     ```bash
     wget https://storage.googleapis.com/hadoop-lib/gcs/gcs-connector-hadoop3-latest.jar -P /path/to/spark/jars/
     ```

4. **Copy JAR Files to Spark’s `jars` Directory**:
   ```bash
   cp *.jar /path/to/spark/jars
   ```
# Copy required JARs
COPY hadoop-aws-3.3.4.jar /opt/spark/jars/
COPY aws-java-sdk-bundle-1.11.900.jar /opt/spark/jars/
COPY hudi-spark3.4-bundle_2.12-0.14.0.jar /opt/spark/jars/
---

## Step 3: Configure AWS CLI for S3 Access

1. **Install AWS CLI**:
   ```bash
   curl "https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip" -o "awscliv2.zip"
   unzip awscliv2.zip
   sudo ./aws/install
   aws --version
   ```

2. **Configure AWS CLI**:
   ```bash
   aws configure
   ```
   Provide your AWS Access Key, Secret Key, and Default Region.

---

## Step 4: Configure Spark with Required Settings

1. **Create a `spark-defaults.conf` File**:

   Add the following configurations to `spark-defaults.conf`:

   ```properties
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
   ```

---

## Step 5: Start the Spark Thrift Server

1. **Use the Following Command**:
   ```bash
   $SPARK_HOME/sbin/start-thriftserver.sh --properties-file /path/to/spark-defaults.conf
   ```

2. **Verify the Server**:
   Check the logs to ensure the Thrift server is running correctly.

---

## Step 6: Configure DBT Profiles for Spark Thrift Server

1. **Create a `profiles.yml` File**:
   Add the following configurations:

   ```yaml
   dbt_demo:
  target: dev
  config:
    send_anonymous_usage_stats: false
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
   ```

2. **Run DBT Models**:
   Use the `dbt run` command to execute your models.

---

=============================================================================================================
AWS EC2 AWS#111111111111 - This cmd can also be used to directly start thrift server with configs

./sbin/start-thriftserver.sh \
 --master local[*] \
 --driver-memory 4G \
 --executor-memory 4G \
 --conf "spark.serializer=org.apache.spark.serializer.KryoSerializer" \
 --conf "spark.sql.hive.convertMetastoreParquet=false" \
 --conf "spark.sql.extensions=org.apache.spark.sql.hudi.HoodieSparkSessionExtension,org.apache.iceberg.spark.extensions.IcebergSparkSessionExtensions" \
 --conf "spark.hadoop.fs.s3a.aws.credentials.provider=com.amazonaws.auth.DefaultAWSCredentialsProviderChain" \
 --conf "spark.hadoop.fs.s3a.endpoint=s3.amazonaws.com" \
 --conf "spark.hadoop.fs.s3a.impl=org.apache.hadoop.fs.s3a.S3AFileSystem" \
 --conf "hoodie.datasource.hive_sync.enable=true" \
 --conf "hoodie.datasource.hive_sync.use_glue=true" \
 --conf "hoodie.datasource.hive_sync.sync_as_data_source_table=true" \
 --conf "spark.sql.hive.thriftServer.singleSession=true" \
 --conf "spark.sql.catalogImplementation=hive" \
 --conf "spark.sql.catalog.hive.metastore=glue" \
 --conf "hoodie.datasource.hive_sync.partition_extractor_class=org.apache.hudi.hive.MultiPartKeysValueExtractor" \
 --conf "spark.sql.hive.thriftServer.singleSession=true" \
 --conf "spark.hadoop.hive.server2.authentication=NONE" \
 --conf "hoodie.datasource.write.keygenerator.class=org.apache.hudi.keygen.NonpartitionedKeyGenerator" \
 --conf "hoodie.datasource.write.table.type=COPY_ON_WRITE" \
 --conf "spark.sql.thriftServer.protocol=binary" \
 --conf "spark.sql.thriftServer.bindAddress=0.0.0.0" \
 --conf "spark.driver.bindAddress=0.0.0.0" \
 --conf "spark.sql.catalog.glue_catalog=org.apache.iceberg.spark.SparkCatalog" \
 --conf "spark.sql.catalog.glue_catalog.catalog-impl=org.apache.iceberg.aws.glue.GlueCatalog" \
 --conf "spark.sql.catalog.glue_catalog.io-impl=org.apache.iceberg.aws.s3.S3FileIO" \
 --conf "spark.sql.thriftServer.singleSession=true" \
 --conf "spark.sql.catalog.gcp_catalog.type=hadoop" \
 --conf "spark.hadoop.fs.defaultFS=gs://aws-gcp-dbt-demo/Migration/" \
 --conf "spark.sql.catalog.glue_catalog.warehouse=s3a://arc-dbt-demo/tabular/" \
 --conf "spark.eventLog.enabled=true" \
 --conf "spark.eventLog.dir=s3a://aws-gcp-dbt-demo/logs/" \
 --conf "spark.sql.warehouse.dir=s3a://arc-dbt-demo/tabular/" 
 =============================================================================================================
 PORT FORWARD CMD When running DBT JObs from local mashine

 ssh -L 10000:localhost:10000 rajnikantv@100.28.147.47

 =============================================================================================================
 For S3 in Hudi:
dbt run --target dev

For GCP in Iceberg
dbt run --target gcp_iceberg

to check conectivity use below command
dbt debug --target gcp_iceberg

