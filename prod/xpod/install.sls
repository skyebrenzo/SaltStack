{% from 'common/env_vars.sls' import env,stype %}
{% from 'tomcat/inc.sls' import rpm_webapp_prefix %}
{% from 'symphony/repos.sls' import webapps_repo %}
{% from 'symphony/vers.sls' import sbe_vers,sbe_install_latest %}

{% if stype == 'xpod' or 'xpod' in stype %} #{

{% if sbe_install_latest %} #{
{### latest versions ############################################}
symphony_install_xpod:
  pkg.latest:
    - fromrepo: {{ webapps_repo }}
    - pkgs:
      - symphony-xpod

{% else %}
{### fixed versions ###########################################}
symphony_install_xpod_vers:
  pkg.installed:
    - fromrepo: {{ webapps_repo }}
    - pkgs:
      - symphony-xpod: {{ sbe_vers }}

{% endif %} #}

{% endif %} #}

