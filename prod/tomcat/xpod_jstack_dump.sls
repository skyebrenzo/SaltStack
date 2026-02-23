{# run script to generate thread dump and store inside /data/thread_dump.{date + time}.json #}


xpod_jstack_dump:
  cmd.script:
    - source: salt://tomcat/files/xpod_jstack_dump.sh
    - cwd: /tmp/
