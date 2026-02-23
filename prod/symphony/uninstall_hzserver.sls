{% from 'common/env_vars.sls' import env,stype,hostname,domain %}
{% from 'symphony/repos.sls' import webapps_repo %}

{% set tomcat_install_dir = '/opt/tomcat' %}
{% set install_hz_server = salt['grains.get']('hz_server', False) %}

{% if install_hz_server == True %} 

symphony_remove_sharedlibs:
  pkg.removed:
    - name: symphony-shared-libs
    - fromrepo: {{ webapps_repo }}

symphony_uninstall_hazelcast:
  pkg.removed:
    - name: symphony-shared-hazelcast-server
    - fromrepo: {{ webapps_repo }}

symphony_remove_webapps_dir:
  cmd.run:
    - name: rm -rf {{ tomcat_install_dir }}/webapps
    - unless: test ! -d {{ tomcat_install_dir }}/webapps
{% endif %}
