{% from 'common/env_vars.sls' import stype %}

{% if stype == 'tomcat' or 'tomcat' in stype %}

pods_chat_services_tomcat_start:
  service.running:
    - name: tomcat

{% endif %}
