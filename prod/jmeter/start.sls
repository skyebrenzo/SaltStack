{% from 'common/env_vars.sls' import stype with context %}

{% if stype == 'jmeter' or 'jmeter' in stype %}

jmeter:
  service.running:
    - enable: True
    - full_restart: True

{% endif %}
