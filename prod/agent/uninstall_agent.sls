{% from 'common/env_vars.sls' import stype %}
{% from 'tomcat/inc.sls' import rpm_webapp_prefix %}
{% from 'symphony/repos.sls' import webapps_repo %}

{% if stype == 'tomcat' or 'tomcat' in stype %}
symphony_uninstall_nexus_agent:
  pkg.removed:
    - fromrepo: {{ webapps_repo }}
    - pkgs:
      - {{ rpm_webapp_prefix }}nexus-agent
{% endif %}
