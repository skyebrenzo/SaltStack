

{% from 'monitor/common/inc.sls' import monitoring_host, sensu_api_key, sensu_enable -%}
{% from 'common/env_vars.sls' import hostname -%}

{% if sensu_enable %}

{% set under_construction = salt['grains.get']('under_construction', false) -%}
{% set reason = salt['pillar.get']('silence_reason', "Silenced by salt") -%}

{% if under_construction %}
{% set expire = 259200 -%}
{% else %}
{% set expire = salt['pillar.get']('silence_expiry', 3600) -%}
{% endif %}

monitor_client_sensu_utils_silence_alerts_1hr:
  cmd.run:
    - name: >
        curl -s -i -X POST -H 'Content-Type: application/json' -d '{"subscription": "client:{{ hostname }}", "expire": {{ expire }}, "reason": "{{ reason }}" }' http://admin:{{ sensu_api_key }}@{{ monitoring_host }}:4567/silenced
{% endif %}