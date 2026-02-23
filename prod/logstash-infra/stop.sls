logstash_infra_stop_service_dead:
  service.dead:
    - name: logstash
    - enable: False
