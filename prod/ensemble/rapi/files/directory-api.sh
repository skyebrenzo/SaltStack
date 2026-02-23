#!/bin/bash

# This file is under salt control salt://ensemble/rapi/files/directory-api.sh

{% from 'common/jolokia.sls' import jolokia_jar,rapi -%}
workingdir="$(dirname $(dirname "$0"))"

java -Dcom.sun.management.jmxremote=true -Dcom.sun.management.jmxremote.port=10485 -Dcom.sun.management.jmxremote.rmi.port=10485 -Dcom.sun.management.jmxremote.ssl=false -Dcom.sun.management.jmxremote.authenticate=false -XX:+PrintGC -XX:+PrintGCDetails -XX:+PrintGCDateStamps -Xloggc:/data/markit-directory-api/logs/gc.log -javaagent:{{ jolokia_jar }}=port={{ rapi.port }},host=*,agentContext=/{{ rapi.context }} $DIR_API_SERVER_OPTS -classpath /data/markit-directory-api/config:/opt/markit-directory-api/markit-directory-api.jar:/opt/markit-directory-api/lib/* com.markit.collab.directory.restapi.server.DirectoryApiMain -port {{ port }} > /dev/null 2>&1
