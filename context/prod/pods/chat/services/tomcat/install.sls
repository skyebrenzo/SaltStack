# -------------------------------------------------------------------
# Install tomcat
# -------------------------------------------------------------------
{% from 'common/env_vars.sls' import env,pod_defaults,pod_config %}
{% from 'symphony/repos.sls' import services_repo %}

{% set service_tomcat_vers = salt['pillar.get'](pod_config   + ':service_tomcat_vers','') %}
{% set service_tomcat_vers = salt['pillar.get'](pod_defaults + ':service_tomcat_vers',service_tomcat_vers) %}

pods_chat_services_tomcat_echo1:
  cmd.run:
    - name: echo "service_tomcat_vers:"" {{ service_tomcat_vers }} "

pods_chat_services_tomcat_install_cache:
  cmd.run:
    - name: yum makecache

# -------------------------------------------------------------------
# Install latest from repo
# -------------------------------------------------------------------
{% if service_tomcat_vers is not defined or service_tomcat_vers == '' %} #{
pods_chat_services_tomcat_install:
  pkg.installed:
    - name: tomcat
    - fromrepo: {{ services_repo }}
{% else %}
# -------------------------------------------------------------------
# Install specific version from repo
# -------------------------------------------------------------------
pods_chat_services_tomcat_install_vers:
  pkg.installed:
    - fromrepo: {{ services_repo }}
    - pkgs:
      - tomcat: {{ service_tomcat_vers }}
{% endif %} #}

