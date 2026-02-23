logstash_infra_force_stop_service_dead:
  service.dead:
    - name: logstash
    - enable: False

logstash_infra_force_stop_pkill:
  cmd.run:
    - name: pkill -u logstash -KILL > /dev/null 2>&1 || exit 0
    - onlyif: pgrep -u logstash
