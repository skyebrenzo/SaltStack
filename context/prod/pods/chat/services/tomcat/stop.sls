{% from 'common/env_vars.sls' import stype with context %}

{% if stype == 'tomcat' or 'tomcat' in stype %}

pods_chat_services_tomcat_stop:
  service.dead:
    - name: tomcat

{% endif %}
