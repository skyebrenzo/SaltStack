{% from 'monitor/common/inc.sls' import sensu_enable -%}
{% if sensu_enable %}
monitor-server-stop-sensu-client:
  service.dead:
    - name: sensu-client
{% endif %}