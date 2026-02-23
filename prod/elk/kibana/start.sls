{% from 'common/env_vars.sls' import stype with context %}

{% if stype == 'kibana' or 'kibana' in stype %}

kibana_start:
  service.running:
    - name: kibana
    - enable: False

{% endif %}
