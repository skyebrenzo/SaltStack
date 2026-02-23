{% from 'monitor/common/inc.sls' import sensu_enable -%}
{% if sensu_enable %}

{% set oss = salt['grains.get']('os') -%}
{%  if oss == 'CentOS' or  'CentOS' in oss -%}
include:
  - monitor.client.sensu.install
  - monitor.client.sensu.config
{%  endif -%}
{% endif %}
