{% from 'monitor/common/inc.sls' import monitoring_host, sensu_api_key, sensu_enable -%}
{% from 'common/env_vars.sls' import hostname -%}
{% if sensu_enable %}
monitor_client_sensu_utils_unsilence_alerts:
  cmd.run:
    - name: >
        curl -s -i -X POST -H 'Content-Type: application/json' -d '{"subscription": "client:{{ hostname }}" }' http://admin:{{ sensu_api_key }}@{{ monitoring_host }}:4567/silenced/clear
{% endif %}