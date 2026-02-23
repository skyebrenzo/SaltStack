{% from 'common/env_vars.sls' import pod_region,pod_defaults,pod_config,stype,sym_vers_minor %}
{% from 'tomcat/inc.sls' import rpm_webapp_prefix %}
{% from 'symphony/repos.sls' import webapps_repo %}
{% from 'symphony/vers.sls' import sbe_vers,sbe_install_latest %}

{% set install_keymanager = salt['pillar.get'](pod_config + ':install_keymanager') %}
{% if install_keymanager is not defined or install_keymanager == '' %}
{% set install_keymanager = salt['pillar.get'](pod_defaults + ':install_keymanager', True) %}
{% endif %}

{% set install_agent = True %}

{% if sym_vers_minor|int > 50 %}
{% set install_agent = False %}
{% endif %}

{% if install_agent %}

{% if stype == 'tomcat' or 'tomcat' in stype %}
nexus_agent_install_test:
  cmd.run:
    - name: echo "install_keymanager flag:"" {{ install_keymanager}}"

{% if install_keymanager %}

nexus_agent_install_starting:
  cmd.run:
    - name: echo "Installing Agent"

{% if sbe_install_latest %}
{### latest versions ############################################}
symphony_install_nexus_agent:
  pkg.latest:
    - fromrepo: {{ webapps_repo }}
    - pkgs:
      - {{ rpm_webapp_prefix }}nexus-agent

{% else %}
{### fixed versions ###########################################}
symphony_install_nexus_agent_vers:
  pkg.installed:
    - fromrepo: {{ webapps_repo }}
    - pkgs:
      - {{ rpm_webapp_prefix }}nexus-agent: {{ sbe_vers }}

{% endif %}

{% else %}

nexus_agent_install_passing:
  cmd.run:
    - name: echo "Agent will not be installed Keymanager is On Prem"

{% endif %}
{% endif %}
{% endif %}