{% from 'common/env_vars.sls' import env,client_short,pod_region,hostname,domain,stype,zk_quorum2 %}

{% set wenger_dir = '/data/utils' %}

log_aggregator_service:
  file.managed:
    - name: /etc/systemd/system/log-aggregator.service
    - source: salt://wenger/log_aggregator/log_aggregator_service.jinja
    - template: jinja
    - defaults:
        pod_env: {{ client_short }}
        zk_quorum: {{ zk_quorum2 }}
        wenger_dir: {{ wenger_dir }}
        keystore: {{ wenger_dir }}/certs/blank.keystore
        truststore: {{ wenger_dir }}/certs/tomcat.truststore

log_aggregator_reload:
  cmd.run:
    - name: systemctl daemon-reload

log-aggregator:
  service.running:
    - enable: False

