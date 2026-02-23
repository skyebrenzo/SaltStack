{% from 'common/env_vars.sls' import env,pod_defaults,pod_config %}
{% from 'symphony/repos.sls' import services_repo %}

{% set service_kafka_vers = salt['pillar.get'](pod_config + ':service_kafka_vers') %}
{% if service_kafka_vers is not defined or service_kafka_vers == '' %}
{% set service_kafka_vers = salt['pillar.get'](pod_defaults + ':service_kafka_vers') %}
{% endif %}

kafka_test1:
  cmd.run:
    - name: echo "service_kafka_vers:"" {{ service_kafka_vers }} "

{% if service_kafka_vers is not defined or service_kafka_vers == '' %} #{
{### latest version ###########################################}
kafka_install:
  pkg.installed:
    - name: kafka
    - fromrepo: symphony_services

{% else %}
{### fixed versions ###########################################}
kafka_install_vers:
  pkg.installed:
    - fromrepo: {{ services_repo }}
    - pkgs:
      - kafka: {{ service_kafka_vers }}
{% endif %} #}

