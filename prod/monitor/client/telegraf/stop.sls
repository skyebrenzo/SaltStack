{% from 'monitor/common/inc.sls' import telegraf_enable -%}
{% if telegraf_enable %}
monitoring_telegraf_stop:
  service.dead:
    - name: telegraf
{% endif %}