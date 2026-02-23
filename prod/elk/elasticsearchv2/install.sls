{% from 'common/env_vars.sls' import pod_defaults,pod_config,stype %}

{% set service_elasticsearchv2_vers = salt['pillar.get'](pod_defaults + ':service_elasticsearchv2_vers', '1:6.3.0') -%}
{% set service_elasticsearchv2_vers = salt['pillar.get'](pod_config + ':service_elasticsearchv2_vers', service_elasticsearchv2_vers) -%}

{% if stype == 'elasticsearch' or 'elasticsearch' in stype %}

elk_elasticsearchv2_vers:
  cmd.run:
    - name: echo DEPLOYING elasticsearch version {{ service_elasticsearchv2_vers }}

elk_install_elasticsearch_v2:
  pkg.installed:
    - name: elasticsearchv2
    - fromrepo: symphony_services
    - version: {{ service_elasticsearchv2_vers }}


elk_install_curator:
  pkg.installed:
    - name: elasticsearch-curator

{% endif %}
