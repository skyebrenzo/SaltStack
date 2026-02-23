#!/bin/bash

SERVICES=("\/data\/zookeeper\/config\/zoo\.cfg" "kafka\.Kafka" "solr" "mongo" "elasticsearch" "tomcat\/config" "\/usr\/sbin\/nginx" "master\.HMaster" "HRegionServer" "namenode\.NameNode" "namenode\.SecondaryNameNode" "datanode\.DataNode" "NodeManager" "ResourceManager" "JournalNode")

for s in "${SERVICES[@]}"; do
  if ps -ef | grep "$s" | grep -v grep > /dev/null
  then
    echo "   $s: OK"
  else
    echo "   $s: FAIL"
  fi
done
