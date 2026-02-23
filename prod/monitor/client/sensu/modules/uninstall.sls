{% from 'monitor/common/inc.sls' import sensu_enable -%}
{% if sensu_enable %}
python_module_uninstall:
  pkg.removed:
    - pkgs:
      - python-pymongo
{% endif %}