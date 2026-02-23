elk_collector_reload_method1:
  cmd.run:
    - name: kill -1 $(pgrep -u logstash java)
