{% from 'monitor/common/inc.sls' import telegraf_enable -%}
{% if telegraf_enable %}
monitoring_telegraf_start:
  service.running:
    - name: telegraf
    - enable: False
    - restart: True
{% endif %}