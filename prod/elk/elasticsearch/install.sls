{% from 'common/env_vars.sls' import pod_defaults,pod_config %}

{% set service_elasticsearch_vers = salt['pillar.get'](pod_defaults + ':service_elasticsearch_vers', '1:1.6.2-2') -%}
{% set service_elasticsearch_vers = salt['pillar.get'](pod_config + ':service_elasticsearch_vers', service_elasticsearch_vers) -%}

elk_elasticsearch_vers:
  cmd.run:
    - name: echo elasticsearch version {{ service_elasticsearch_vers }}

elk_install_elasticsearch:
  pkg.installed:
    - name: elasticsearch
    - fromrepo: symphony_services
    - version: {{ service_elasticsearch_vers }}

