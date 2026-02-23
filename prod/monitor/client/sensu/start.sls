{% from 'monitor/common/inc.sls' import sensu_enable -%}
{% if sensu_enable %}
sensu-client_start:
  cmd.run:
  - name: systemctl start sensu-client
{% endif %}