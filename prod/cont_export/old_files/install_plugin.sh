#!/bin/bash

#this script deploys packaged plugins from artifactory into ES


DIRECTORY=/opt/elasticsearch/plugins/watcher
DIRECTORY2=/opt/elasticsearch/plugins/license


if [ ! -d "$DIRECTORY" ]; then
  mkdir -p /opt/elasticsearch/plugins/license
fi


if [ ! -d "$DIRECTORY" ]; then
  mkdir -p /opt/elasticsearch/plugins/watcher
fi

wget --password=m@rc1194$ --user=mmarcic -P /opt/elasticsearch/plugins/watcher \
https://repo.symphony.com/artifactory/simple/services/elasticsearch/elasticsearch/plugins/watcher-1.0.1.zip

wget --password=m@rc1194$ --user=mmarcic -P /opt/elasticsearch/plugins/license \
https://repo.symphony.com/artifactory/simple/services/elasticsearch/elasticsearch/plugins/license-1.0.0.zip

unzip /opt/elasticsearch/plugins/watcher/watcher*.zip -d /opt/elasticsearch/plugins/watcher
unzip /opt/elasticsearch/plugins/license/license*.zip -d /opt/elasticsearch/plugins/license







