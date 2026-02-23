
monitor-server-stop-sensu-service:
  service.dead:
    - name: sensu-service

monitor-server-stop-sensu-server:
  service.dead:
    - name: sensu-server

monitor-server-stop-sensu-client:
  service.dead:
    - name: sensu-client

monitor-server-stop-sensu-api:
  service.dead:
    - name: sensu-api

monitor-server-stop-grafana:
  service.dead:
    - name: grafana

monitor-server-stop-uchiwa:
  service.dead:
    - name: uchiwa

monitor-server-stop-rabbitmq-server:
  service.dead:
    - name: rabbitmq-server

monitor-server-stop-newrelic-sysmond:
  service.dead:
    - name: newrelic-sysmond

