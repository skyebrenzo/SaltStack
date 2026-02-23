{% from 'common/env_vars.sls' import stype %}

{% if stype == 'mt-hazelcast' or 'mt-hazelcast' in stype %}
stop_hzserver:
  service.dead:
    - name: tomcat
{%  endif %}