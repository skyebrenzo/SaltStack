{% from 'common/env_vars.sls' import env,stype,pod_defaults,pod_config %}
{% from 'symphony/repos.sls' import services_repo %}

{% set service_nginx_vers = salt['pillar.get'](pod_defaults + ':service_nginx_vers', '1.12.2') %}
{% set service_nginx_vers = salt['pillar.get'](pod_config + ':service_nginx_vers', service_nginx_vers) %}

{% if stype == 'nginx' or 'nginx' in stype %}

nginx_test1:
  cmd.run:
    - name: echo "service_nginx_vers:"" {{ service_nginx_vers }} "

nginx_install:
  pkg.installed:
    - name: nginx
    - version: {{ service_nginx_vers }}
    - fromrepo: symphony_nginx_centos_7

{% endif %}
