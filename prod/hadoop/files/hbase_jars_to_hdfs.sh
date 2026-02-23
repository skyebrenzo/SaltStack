#!/bin/bash

HDFS_BIN="/opt/hadoop/bin/hdfs"
HBASE_LIB_DIR='/opt/hbase/lib'
HDFS_HBASE_DIR='/opt/hbase'
HDFS_HBASE_LIB_DIR='/opt/hbase/lib'

HBASE_LIBS="./guava-12.0.1.jar \
            ./hadoop-common-2.2.0.jar \
            ./hadoop-mapreduce-client-core-2.2.0.jar \
            ./hbase-client-0.98.*-hadoop2.jar \
            ./hbase-common-0.98.*-hadoop2.jar \
            ./hbase-hadoop-compat-0.98.*-hadoop2.jar \
            ./hbase-protocol-0.98.*-hadoop2.jar \
            ./hbase-server-0.98.*-hadoop2.jar \
            ./high-scale-lib-1.1.1.jar \
            ./htrace-core-2.04.jar \
            ./netty-3.6.6.Final.jar \
            ./protobuf-java-2.5.0.jar \
            ./zookeeper-3.4.6.jar"

echo -e "local dir: $HBASE_LIB_DIR\n"
cd $HBASE_LIB_DIR

echo -e "making hdfs lib dir:"
echo -e "hdfs dfs -mkdir -p $HDFS_HBASE_LIB_DIR\n"
$HDFS_BIN dfs -mkdir -p $HDFS_HBASE_LIB_DIR

echo "copying libs to hdfs:"
echo $HDFS_BIN dfs -put $HBASE_LIBS $HDFS_HBASE_LIB_DIR
$HDFS_BIN dfs -put $HBASE_LIBS $HDFS_HBASE_LIB_DIR

echo "changing ownership:"
echo -e "$HDFS_BIN dfs -chown -R hbase:hbase $HDFS_HBASE_DIR\n"
$HDFS_BIN dfs -chown -R hbase:hbase $HDFS_HBASE_DIR
