logstash_infra_start_service:
  service.running:
    - name: logstash
    - enable: True
