{% from 'monitor/common/inc.sls' import sensu_enable -%}
{% if sensu_enable %}
{% from 'common/env_vars.sls' import stype -%}

{% if stype == 'mongo' or 'mongo' in stype -%}
  install_pymongo:
    pkg.installed:
    - name: python-pymongo
{% endif %}
{% endif %}
