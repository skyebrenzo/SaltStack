{% from 'common/env_vars.sls' import hostname,domain,stype %}
{% from 'tomcat/inc.sls' import rpm_webclient_prefix %}

{% set tomcat_install_dir = '/opt/tomcat' %}
{% set sfe_install_dir = '/data/tomcat/frontend' %}

{% if stype == 'tomcat' or 'tomcat' in stype %}
symphony_remove_webclients_wildcard:
  cmd.run:
    - name: yum erase -y '{{ rpm_webclient_prefix }}*'

{% endif %}
