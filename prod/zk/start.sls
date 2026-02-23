{% from 'common/env_vars.sls' import stype %}

{% if stype == 'zookeeper' or 'zookeeper' in stype %}

zookeeper_start:
  service.running:
    - name: zookeeper
    - enable: False

{% endif %}
