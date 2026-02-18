#!/bin/bash

#IT IS RUNNING SCRIPT , NEEDS IMPROVEMENTS TO MAKE IT MORE AUTOMATED WITH ALL REQUIRED SETUP
cd ~
sudo apt update
sudo apt install openjdk-11-jdk -y
java -version
cd /opt
sudo wget wget https://dlcdn.apache.org/spark/spark-3.5.3/spark-3.5.3-bin-hadoop3.tgz
sudo tar xvf spark-3.5.3-bin-hadoop3.tgz
sudo mv spark-3.5.3-bin-hadoop3 spark
# download hudi bundle for spark 3.4
# wget https://repo1.maven.org/maven2/org/apache/hudi/hudi-spark3.4-bundle_2.12/0.14.0/hudi-spark3.4-bundle_2.12-0.14.0.jar
#Hadoop AWS JAR (compatible with your Hadoop version): For Hadoop 3.x, you can download hadoop-aws JAR like this:
wget https://repo1.maven.org/maven2/org/apache/hadoop/hadoop-aws/3.3.4/hadoop-aws-3.3.4.jar
#AWS SDK JAR (for S3 support): You’ll also need the AWS SDK for Java JAR. Here’s how to download it:
wget https://repo1.maven.org/maven2/com/amazonaws/aws-java-sdk-bundle/1.12.367/aws-java-sdk-bundle-1.12.367.jar

/opt/spark/sbin/stop-thriftserver.sh
# /opt/spark/sbin/start-thriftserver.sh   --master local[*]   --hiveconf hive.server2.thrift.bind.host=0.0.0.0   --hiveconf hive.server2.thrift.port=10000   --hiveconf hive.server2.authentication=NOSASL
# /opt/spark-3.4.4-bin-hadoop3/sbin/start-thriftserver.sh --master local[*] --hiveconf hive.server2.thrift.bind.host=0.0.0.0 --hiveconf hive.server2.thrift.port=10000 --hiveconf hive.server2.authentication=NOSASL --conf spark.hadoop.fs.s3a.impl=org.apache.hadoop.fs.s3a.S3AFileSystem --conf spark.hadoop.fs.s3a.access.key=AKIAZPPUV52KHGWVSB54 --conf spark.hadoop.fs.s3a.secret.key="" --conf spark.hadoop.fs.s3a.endpoint=s3.amazonaws.com
./sbin/start-thriftserver.sh \
  --master local[*] \
  --hiveconf hive.server2.thrift.bind.host=0.0.0.0 \
  --hiveconf hive.server2.thrift.port=10000 \
  --hiveconf hive.server2.authentication=NOSASL \
  --conf spark.hadoop.fs.s3a.impl=org.apache.hadoop.fs.s3a.S3AFileSystem \
  --conf spark.hadoop.fs.s3a.access.key="" \
  --conf spark.hadoop.fs.s3a.secret.key="" \
  --conf spark.hadoop.fs.s3a.endpoint=s3.amazonaws.com \
  --jars /opt/hudi-spark3.4-bundle_2.12-0.14.0.jar

./sbin/start-thriftserver.sh \
  --master local[*] \
  --hiveconf hive.server2.thrift.bind.host=0.0.0.0 \
  --hiveconf hive.server2.thrift.port=10000 \
  --hiveconf hive.server2.authentication=NOSASL \
  --conf spark.hadoop.fs.s3a.impl=org.apache.hadoop.fs.s3a.S3AFileSystem \
  --conf spark.hadoop.fs.s3a.access.key="" \
  --conf spark.hadoop.fs.s3a.secret.key="" \
  --conf spark.hadoop.fs.s3a.endpoint=s3.amazonaws.com \
  --jars /opt/hudi-spark3.4-bundle_2.12-0.14.0.jar,/opt/hadoop-aws-3.3.4.jar,/opt/aws-java-sdk-bundle-1.12.367.jar

  ./sbin/start-thriftserver.sh \
  --master local[*] \
  --hiveconf hive.server2.thrift.bind.host=0.0.0.0 \
  --hiveconf hive.server2.thrift.port=10000 \
  --hiveconf hive.server2.authentication=NOSASL \
  --conf spark.hadoop.fs.s3a.impl=org.apache.hadoop.fs.s3a.S3AFileSystem \
  --conf spark.hadoop.fs.s3a.access.key="" \
  --conf spark.hadoop.fs.s3a.secret.key="" \
  --conf spark.hadoop.fs.s3a.endpoint=s3.amazonaws.com \
  --conf spark.serializer=org.apache.spark.serializer.KryoSerializer \
  --conf spark.kryo.registrator=org.apache.hudi.common.util.HoodieCommonKryoRegistrar \
  --conf spark.kryoserializer.buffer.max=512m \
  --conf spark.kryoserializer.buffer=64m \
  --packages org.apache.hudi:hudi-spark3.4-bundle_2.12:0.14.0 \
  --jars /opt/hudi-spark3.4-bundle_2.12-0.14.0.jar,/opt/hadoop-aws-3.3.4.jar,/opt/aws-java-sdk-bundle-1.12.367.jar


./sbin/start-thriftserver.sh \
  --master local[*] \
  --hiveconf hive.server2.thrift.bind.host=0.0.0.0 \
  --hiveconf hive.server2.thrift.port=10000 \
  --hiveconf hive.server2.authentication=NOSASL \
  --conf spark.hadoop.fs.s3a.impl=org.apache.hadoop.fs.s3a.S3AFileSystem \
  --conf spark.hadoop.fs.s3a.access.key="" \
  --conf spark.hadoop.fs.s3a.secret.key="" \
  --conf spark.hadoop.fs.s3a.endpoint=s3.amazonaws.com \
  --conf spark.serializer=org.apache.spark.serializer.KryoSerializer \
  --conf spark.kryo.registrator=org.apache.hudi.common.util.HoodieCommonKryoRegistrar \
  --conf spark.kryoserializer.buffer.max=512m \
  --conf spark.kryoserializer.buffer=64m \
  --packages org.apache.hudi:hudi-spark3.4-bundle_2.12:0.14.0,org.apache.hadoop:hadoop-aws:3.3.4,com.amazonaws:aws-java-sdk-bundle:1.12.367

./sbin/start-thriftserver.sh \
  --master local[*] \
  --hiveconf hive.server2.thrift.bind.host=0.0.0.0 \
  --hiveconf hive.server2.thrift.port=10000 \
  --hiveconf hive.server2.authentication=NOSASL \
  --conf spark.hadoop.fs.s3a.impl=org.apache.hadoop.fs.s3a.S3AFileSystem \
  --conf spark.hadoop.fs.s3a.access.key="" \
  --conf spark.hadoop.fs.s3a.secret.key="" \
  --conf spark.hadoop.fs.s3a.endpoint=s3.amazonaws.com \
  --conf spark.serializer=org.apache.spark.serializer.KryoSerializer \
  --conf spark.kryo.registrator=org.apache.hudi.common.util.HoodieCommonKryoRegistrar \
  --conf spark.kryoserializer.buffer.max=512m \
  --conf spark.kryoserializer.buffer=64m \
  --packages org.apache.hudi:hudi-spark3.3-bundle_2.12:0.14.0,org.apache.hadoop:hadoop-aws:3.3.4,com.amazonaws:aws-java-sdk-bundle:1.12.367
apt install net-tools
netstat -tuln | grep 10000