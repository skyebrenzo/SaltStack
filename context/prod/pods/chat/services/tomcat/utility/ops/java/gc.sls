# -------------------------------------------------------------------------------
#  Script to run gc on the specific tomcat instance #
# -------------------------------------------------------------------------------

{% set user = 'tomcat' %}

{% set tomcat_pid = salt['cmd.run']("ps -ef | grep /data/tomcat/logs/gc.log | grep -v grep | awk '{print $2}' ") %}

pods_chat_services_tomcat_util_ops_java_gc:
  cmd.run:
      - name: /usr/java/latest/bin/jcmd {{ tomcat_pid }} GC.run
      - runas: {{ user }}
