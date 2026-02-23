{% from 'common/env_vars.sls' import env,pod_defaults,pod_config %}
{% from 'symphony/repos.sls' import services_repo %}

{% set service_mongo_vers = salt['pillar.get'](pod_config + ':service_mongo_vers') %}
{% if service_mongo_vers is not defined or service_mongo_vers == '' %}
{% set service_mongo_vers = salt['pillar.get'](pod_defaults + ':service_mongo_vers') %}
{% endif %}

mongo_test1:
  cmd.run:
    - name: echo "service_mongo_vers:"" {{ service_mongo_vers }} "

{% if service_mongo_vers is not defined or service_mongo_vers == '' %} #{
{### latest version ###########################################}
mongo_install:
  pkg.installed:
    - name: mongo
    - fromrepo: {{ services_repo }}

{% else %}
{### fixed versions ###########################################}
mongo_install_vers:
  pkg.installed:
    - fromrepo: {{ services_repo }}
    - pkgs:
      - mongo: {{ service_mongo_vers }}
{% endif %} #}

install_pymongo:
  pkg.installed:
    - name: python-pymongo
    - version: 2.5.2-5.el7