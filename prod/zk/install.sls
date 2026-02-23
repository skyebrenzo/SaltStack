{% from 'common/env_vars.sls' import env,pod_defaults,pod_config %}
{% from 'symphony/repos.sls' import services_repo %}

{% set service_zookeeper_vers = salt['pillar.get'](pod_defaults + ':service_zookeeper_vers', '1:3.4.6-1') %}
{% set service_zookeeper_vers = salt['pillar.get'](pod_config + ':service_zookeeper_vers', service_zookeeper_vers) %}

zookeeper_test1:
  cmd.run:
    - name: echo "service_zookeeper_vers:"" {{ service_zookeeper_vers }} "

zookeeper_install_cache:
  cmd.run:
    - name: yum makecache

{% if service_zookeeper_vers is not defined or service_zookeeper_vers == '' %} #{
{### latest version ###########################################}
zookeeper_install:
  pkg.installed:
    - name: zookeeper
    - fromrepo: {{ services_repo }}

{% else %}
{### fixed versions ###########################################}
zookeeper_install_vers:
  pkg.installed:
    - fromrepo: {{ services_repo }}
    - pkgs:
      - zookeeper: {{ service_zookeeper_vers }}
{% endif %} #}
