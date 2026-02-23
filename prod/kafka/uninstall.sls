{% set user   = 'kafka' %}
{% set group  = 'kafka' %}

kafka_install:
  pkg.removed:
    - name: kafka

kafka_jolokia_agent_uninstall:
  pkg.removed:
    - name: jolokia_agent

statsd_agent_uninstall:
  pkg.removed:
    - name: java_statsd_client

kafka_metrics_uninstall:
  pkg.removed:
    - name: kafka_statsd_metrics

# -------------------------------------------------------------------
# Fix the race condition makes group pre-exist, which will block 
# package install completely.
# -------------------------------------------------------------------
remove_kafka_user:
  user.absent:
    - name: {{ user }}

remove_kafka_group:
  group.absent:
    - name: {{ group }}