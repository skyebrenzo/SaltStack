{% from 'common/env_vars.sls' import stype with context %}

{% if stype == 'nginx' or 'nginx' in stype %}

nginx_start:
  service.running:
    - name: nginx
    - enable: False

{% endif %}
