{% from 'tomcat/inc.sls' import rpm_webapp_prefix %}
{% from 'common/env_vars.sls' import stype %}

{% set tomcat_install_dir = '/opt/tomcat' %}

{% if stype == 'tomcat' or 'tomcat' in stype %}
symphony_remove_webapps_wildcard:
  cmd.run:
    - name: yum erase -y '{{ rpm_webapp_prefix }}*'

symphony_remove_webapps_dir:
  cmd.run:
    - name: rm -rf {{ tomcat_install_dir }}/webapps
    - unless: test ! -d {{ tomcat_install_dir }}/webapps

{% endif %}
