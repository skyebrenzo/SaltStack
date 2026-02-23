{% from 'common/env_vars.sls' import pod_region,pod_defaults,pod_config,stype %}
{% from 'tomcat/inc.sls' import rpm_webapp_prefix %}
{% from 'symphony/repos.sls' import webapps_repo %}
{% from 'symphony/vers.sls' import sbe_vers,sbe_install_latest %}

{% set install_keymanager = salt['pillar.get'](pod_config + ':install_keymanager') %}
{% if install_keymanager is not defined or install_keymanager == '' %}
{% set install_keymanager = salt['pillar.get'](pod_defaults + ':install_keymanager', True) %}
{% endif %}

{% if stype == 'tomcat' or 'tomcat' in stype %}
keymanager_install_test:
  cmd.run:
    - name: echo "install_keymanager flag:"" {{ install_keymanager}}"

{% if install_keymanager %}

keymanager_install_starting:
  cmd.run:
    - name: echo "Installing KeyManager & KeyManager Auth"

{% if sbe_install_latest %}
{### latest versions ############################################}
symphony_install_keymanager:
  pkg.latest:
    - fromrepo: {{ webapps_repo }}
    - pkgs:
      - {{ rpm_webapp_prefix }}relay

symphony_install_keymanager_auth:
  pkg.latest:
    - fromrepo: {{ webapps_repo }}
    - pkgs:
      - {{ rpm_webapp_prefix }}keyauth

{% else %}
{### fixed versions ###########################################}
symphony_install_keymanager_vers:
  pkg.installed:
    - fromrepo: {{ webapps_repo }}
    - pkgs:
      - {{ rpm_webapp_prefix }}relay: {{ sbe_vers }}

symphony_install_keymanager_auth_vers:
  pkg.installed:
    - fromrepo: {{ webapps_repo }}
    - pkgs:
      - {{ rpm_webapp_prefix }}keyauth: {{ sbe_vers }}

{% endif %}

{% else %}

keymanager_install_passing:
  cmd.run:
    - name: echo "KeyManager & KeyManager Auth will not be installed"

{% endif %}
{% endif %}
