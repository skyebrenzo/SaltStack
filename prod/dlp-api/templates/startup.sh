#!/bin/bash
SYM_ES_JAVAARGS="-Xms300m -Xmx300m -XX:+UseConcMarkSweepGC -XX:+CMSParallelRemarkEnabled -XX:+UseCMSInitiatingOccupancyOnly -XX:CMSInitiatingOccupancyFraction=50 -XX:+ScavengeBeforeFullGC -XX:+CMSScavengeBeforeRemark -XX:+PrintGCDateStamps -verbose:gc -XX:+PrintGCDetails -Dcom.sun.management.jmxremote.port=9999 -Dcom.sun.management.jmxremote.rmi.port=9999 -Dcom.sun.management.jmxremote.authenticate=false -Dcom.sun.management.jmxremote.ssl=false -Djava.rmi.server.hostname={{ hostname }}.{{ domain }} -Dlog4j.configurationFile={{ dlp_install_dir }}/log4j2.xml -Dlog4j2.formatMsgNoLookups=true"
DLP_API_OPTS="-javaagent:{{ jolokia_jar }}=port={{ dlp_api_jolokia.port }},host=*,agentContext=/{{ dlp_api_jolokia.context }}"
STARTUP_FILE={{ dlp_install_dir }}/dlp-api.conf
LOG_LEVEL={{ dlp_log_level }}
LOG_DIR={{ dlp_log_dir }}
SUPPORT_PORTAL_CERTIFICATE={{ dlp_install_dir }}/support-portal.cert

java $SYM_ES_JAVAARGS $DLP_API_OPTS -DLOG_LEVEL=$LOG_LEVEL -DLOG_DIR=$LOG_DIR -Dconfig.file.path=$STARTUP_FILE -Dsupport.portal.public.key.file=$SUPPORT_PORTAL_CERTIFICATE -Dsymapp.protobuf.json.includingDefaultValueFields=false -jar {{ dlp_install_dir }}/dlp-api-fatjar.jar
