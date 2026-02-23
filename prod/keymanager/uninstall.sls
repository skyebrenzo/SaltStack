{% from 'common/env_vars.sls' import stype %}
{% from 'tomcat/inc.sls' import rpm_webapp_prefix %}
{% from 'symphony/repos.sls' import webapps_repo %}

{% if stype == 'tomcat' or 'tomcat' in stype %}
symphony_uninstall_keymanager:
  pkg.removed:
    - fromrepo: {{ webapps_repo }}
    - pkgs:
      - {{ rpm_webapp_prefix }}relay

symphony_uninstall_keymanager_auth:
  pkg.removed:
    - fromrepo: {{ webapps_repo }}
    - pkgs:
      - {{ rpm_webapp_prefix }}keyauth

{% endif %}
