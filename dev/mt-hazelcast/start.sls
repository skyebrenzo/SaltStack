{% from 'common/env_vars.sls' import stype %}

{% if stype == 'mt-hazelcast' or 'mt-hazelcast' in stype %}
start_hzserver:
  service.running:
    - name: tomcat
{%  endif %}