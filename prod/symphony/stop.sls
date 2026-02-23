{% from 'common/env_vars.sls' import stype with context %}

{% if stype == 'nginx' or 'nginx' in stype %}
symphony_stop_nginx:
  service.dead:
    - name: nginx
{% endif %}

{% if stype == 'tomcat' or 'tomcat' in stype %}
symphony_stop_tomcat:
  service.dead:
    - name: tomcat
{% endif %}

{% if stype == 'xpod' or 'xpod' in stype %}
symphony_stop_xpod_client:
  service.dead:
    - name: xpod-client
{% endif %}

