include:
  - monitor.client.sensu.utils.silence-1hr
  - monitor.datadog.downtime_minion_1h

tomcat_force_stop:
  cmd.run:
    - name: pkill -u tomcat > /dev/null 2>&1; echo

tomcat_force_kill:
  cmd.run:
    - name: pkill -9 -u tomcat > /dev/null 2>&1; echo

