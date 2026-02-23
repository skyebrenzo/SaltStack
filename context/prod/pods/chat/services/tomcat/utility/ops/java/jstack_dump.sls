# -------------------------------------------------------------------------------
# run script to generate thread dump and store inside /data/thread_dump.{date + time}.json
# -------------------------------------------------------------------------------

pods_chat_services_tomcat_util_ops_java_jstack_dump:
  cmd.script:
    - source: salt://tomcat/files/util/jstack_dump.sh
    - cwd: /tmp/
