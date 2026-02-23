{% from 'monitor/common/inc.sls' import telegraf_enable -%}
{% if telegraf_enable %}
include:
  - .install
  - .config
  - logrotate.telegraf
{% endif %}
