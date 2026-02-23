#!/bin/bash

# script to make and backup hbase snapshots
#
# dependencies:
#
#   these .jar files need to be copied to hdfs:///data/hbase/lib
#   for the ExportSnapshot M/R class to run:
#
#	 /data/hbase/lib/guava-12.0.1.jar
#	 /data/hbase/lib/hadoop-common-2.2.0.jar
#	 /data/hbase/lib/hadoop-mapreduce-client-core-2.2.0.jar
#	 /data/hbase/lib/hbase-client-0.98.9-hadoop2.jar
#	 /data/hbase/lib/hbase-common-0.98.9-hadoop2.jar
#	 /data/hbase/lib/hbase-hadoop-compat-0.98.9-hadoop2.jar
#	 /data/hbase/lib/hbase-protocol-0.98.9-hadoop2.jar
#	 /data/hbase/lib/hbase-server-0.98.9-hadoop2.jar
#	 /data/hbase/lib/high-scale-lib-1.1.1.jar
#	 /data/hbase/lib/htrace-core-2.04.jar
#	 /data/hbase/lib/netty-3.6.6.Final.jar
#	 /data/hbase/lib/protobuf-java-2.5.0.jar
#	 /data/hbase/lib/zookeeper-3.4.6.jar
#

# make sure HADOOP_HOME is set
if [ -z "$HADOOP_HOME" ]
then
   export HADOOP_HOME="/opt/hadoop"
fi

# make sure HBASE_HOME is set
if [ -z "$HBASE_HOME" ]
then
   export HBASE_HOME="/opt/hbase"
fi

export PATH=$HBASE_HOME/bin:$HADOOP_HOME/bin:$PATH
export HBASE_BIN="$HBASE_HOME/bin/hbase"
export CLASSPATH=`$HBASE_BIN classpath`
export CURRENT_TIME=$(date +"%s")
export OLDEST_SNAPSHOT_TIME=$(($CURRENT_TIME - 604800))   # 604800 secs in 1 week
export SNAPSHOT_SUFFIX="bk-snap-$(date +"%Y-%m-%d-%H-%M")"
#export SNAPSHOT_SUFFIX="bk-snap-`date +\"%Y-%m-%d\"`"
#export SNAPSHOT_SUFFIX="bk-snap"
export EXPORT_TYPE="hdfs-local"

function debug() {
   echo "path is: $PATH"
   echo "hadoop home: $HADOOP_HOME"
   echo "hbase home: $HBASE_HOME"
   echo "classpath is: $CLASSPATH"
}

function usage() {
   echo
   echo "Usage: $0 [snapshot|export] [file|hdfs|s3]"
   echo
   echo "   snapshot           - take a snapshot only"
   echo "   export             - take a snapshot and export to disk"
   echo
   echo "   file <PATH>        - export snapshots to local filesystem"
   echo "   hdfs <PATH>        - export snapshots to hdfs on local cluster"
   echo "   hdfs-remote <URL>  - export snapshots to hdfs on remote cluster"
   echo "   s3 <BUCKET>        - export snapshots to S3"
   echo
   exit 1
}

function run_hbase_cmd() {
   echo "---------------------------------------------"
   echo -e ">>> about to run command:"
   echo "echo $* | $HBASE_BIN shell"
   echo $* | $HBASE_BIN shell
   echo -e "<<<\n\n"
}

# snapshot all symphony tables
function get_all_symphony_tables() {
   export TABLES=`echo "list" | $HBASE_BIN shell | grep '^symphony'`
}

# snapshot only important symphony tables
function get_important_tables_only() {
   export TABLES="symphony-message
                  symphony-external-msg
                  symphony-notification
   "
}

function get_one_table() {
   export TABLES="symphony-message"
}

function get_tables() {
  # production use
  get_all_symphony_tables

  # uncomment to snapshot only specific tables
  #get_important_tables_only

  # for debugging / testing
  #get_one_table
}

function delete_snapshot() {
   CMD="delete_snapshot '$1'"
   run_hbase_cmd $CMD
}

function clean_snapshots() {
   #SNAPSHOT_DATE="2015-01-10"
   #SNAPSHOT_TIME=$(date -d "$SNAPSHOT_DATE" +"%s")
   #echo "snap date: $SNAPSHOT_DATE"
   #echo "snap time: $SNAPSHOT_TIME"
   #echo "oldest snap time: $OLDEST_SNAPSHOT_TIME"
   #if [ $SNAPSHOT_TIME -lt $OLDEST_SNAPSHOT_TIME ]
   #then
      #echo "would delete snapshot"
   #fi

   T=$1
   SNAPSHOT_BASENAME="$1-bk-snap-"
   SNAPSHOTS=`echo "list_snapshots" | $HBASE_BIN shell | grep " $T" | awk '{print $1}'`
   for ea in $SNAPSHOTS
   do
      if [[ $ea == *"$SNAPSHOT_BASENAME"* ]]
      then
         #echo "symphony-message-snap-2015-01-13" | awk -F 'symphony-message-snap-' '{print $2}'
         #SNAPSHOT_DATE=$(echo $ea | awk -F '$SNAPSHOT_BASENAME' '{print $2}')
         #SNAPSHOT_DATE=`echo $ea | awk -F $SNAPSHOT_BASENAME '{print $2}'`
         SNAPSHOT_DATE=`echo $ea | awk -F $SNAPSHOT_BASENAME '{print $2}' | cut -c1-10`
         SNAPSHOT_TIME=$(date -d "$SNAPSHOT_DATE" +"%s")
         echo "SNAP: $ea"
         echo "SNAP DATE: $SNAPSHOT_DATE"
         echo "SNAP TIME: $SNAPSHOT_TIME"
         if [ $SNAPSHOT_TIME -lt $OLDEST_SNAPSHOT_TIME ]
         then
            echo "need to delete snapshot: $ea"
            delete_snapshot $ea
         else
            echo "keeping snapshot: $ea"
         fi
      fi
   done
}

function clean_snapshots_old() {
   T=$1
   SNAP_BASE="$1-$SNAPSHOT_SUFFIX"
   SNAPSHOTS=`echo "list_snapshots" | $HBASE_BIN shell | grep " $T" | awk '{print $1}'`
   for ea in $SNAPSHOTS
   do
      echo "SNAP: $ea"
      if [ "$ea" == "$SNAP_BASE-3" ]
      then
         echo "remove $ea"
         CMD="remove_snapshot '$ea'"
         run_hbase_cmd $CMD
      elif [ "$ea" == "$SNAP_BASE-2" ]
      then
         echo "rename $ea to $SNAP_BASE-3"
         CMD="rename_snapshot '$ea' '$SNAP_BASE-3'"
         run_hbase_cmd $CMD
      elif [ "$ea" == "$SNAP_BASE-1" ]
      then
         echo "rename $ea to $SNAP_BASE-2"
         CMD="rename_snapshot '$ea' '$SNAP_BASE-2'"
         run_hbase_cmd $CMD
      elif [ "$ea" == "$SNAP_BASE" ]
      then
         echo "rename $ea to $SNAP_BASE-1"
         CMD="rename_snapshot '$ea' '$SNAP_BASE-1'"
         echo "CMD to run: $CMD"
         run_hbase_cmd $CMD
      else
         echo "ignoring: $ea"
      fi
   done
}

function make_snapshot() {
   CMD="snapshot '$1', '$1-$SNAPSHOT_SUFFIX'"

   echo "---------------------------------------------"
   echo -e ">>> about to run snapshot command:"
   echo "echo $CMD | $HBASE_BIN shell"
   echo $CMD | $HBASE_BIN shell
   echo -e "<<<\n\n"
}

function do_export() {
   #$HBASE_BIN org.apache.hadoop.hbase.snapshot.ExportSnapshot -snapshot $SNAP_SHOTNAME -copy-to $HBASE_BACKUP_DIR
   echo "---------------------------------------------"
   echo -e ">>> about to run export command:"
   echo "$HBASE_BIN org.apache.hadoop.hbase.snapshot.ExportSnapshot -snapshot $1 -copy-to $2"
   $HBASE_BIN org.apache.hadoop.hbase.snapshot.ExportSnapshot -snapshot $1 -copy-to $2
   echo -e "<<<\n\n"
}

function export_snapshot() {
   SNAPSHOT_NAME="$1-$SNAPSHOT_SUFFIX"

   if [ "$EXPORT_TYPE" == "file-local" ]
   then
      #export HBASE_BACKUP_DIR="file:///tmp/backups/hbase"
      export HBASE_BACKUP_DIR="file://$DEST_PATH"
   elif [ "$EXPORT_TYPE" == "hdfs-local" ]
   then
      #export HBASE_BACKUP_DIR="/backups/hbase"
      export HBASE_BACKUP_DIR="$DEST_PATH"
   elif [ "$EXPORT_TYPE" == "hdfs-remote" ]
   then
      #export HBASE_BACKUP_DIR="hdfs://<srv2>:8020/backups/hbase"
      export HBASE_BACKUP_DIR="$DEST_PATH"
   elif [ "$EXPORT_TYPE" == "s3" ]
   then
      echo "perhaps use s3cmd or just use s3n:/// url"
      # export HBASE_BACKUP_DIR="s3n://<bucket_name>/hbase/<snapshot_name>"
      # export HBASE_BACKUP_DIR="s3n://key:secret@<bucket_name>/hbase/<snapshot_name>"
   fi
   do_export $SNAPSHOT_NAME $HBASE_BACKUP_DIR
}

function main() {
   if [ $# -lt 1 ]
   then
      usage
   else
      if [ $1 == "snapshot" ]
      then
        export CMD="snapshot"
      elif [ $1 == "export" ]
      then
        export CMD="export"
        if [ $2 == "file" ]
        then
           export EXPORT_TYPE="file-local"
           export DEST_PATH=$3
           rm -rf $DEST_PATH.last
           mv $DEST_PATH $DEST_PATH.last
        elif [ $2 == "hdfs" ]
        then
           export EXPORT_TYPE="hdfs-local"
           export DEST_PATH=$3
        elif [ $2 == "hdfs-remote" ]
        then
           export EXPORT_TYPE="hdfs-remote"
           export DEST_PATH=$3
        elif [ $2 == "s3" ]
        then
           export EXPORT_TYPE="s3"
           export DEST_PATH=$3
        else
           usage
        fi
        echo "export type: $EXPORT_TYPE"
        echo "destination path: $DEST_PATH"
      fi
   fi

   get_tables
   for T in $TABLES
   do
      echo "============================================= table: $T"
      clean_snapshots $T
      make_snapshot $T
      if [ "$1" == "export" ]
      then
        export_snapshot $T
      fi
   done
}

main $*
