{% from 'monitor/common/inc.sls' import monitoring_host, sensu_api_key, sensu_enable -%}
{% from 'common/env_vars.sls' import hostname -%}

{% if sensu_enable %}
monitor_client_sensu_utils_validate_client:
  cmd.script:
    - name: validate_client.sh -h={{ monitoring_host }} -c={{ hostname }} -k={{ sensu_api_key }}
    - source: salt://monitor/client/sensu/utils/bin/validate_client.sh
{% endif %}