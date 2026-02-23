{% from 'common/env_vars.sls' import pod_defaults,pod_config %}

{% set service_kibana_vers = salt['pillar.get'](pod_defaults + ':service_kibana_vers', '4.0.3-1') -%}
{% set service_kibana_vers = salt['pillar.get'](pod_config + ':service_kibana_vers', service_kibana_vers) -%}

elk_kibana_vers:
  cmd.run:
    - name: echo kibana version {{ service_kibana_vers }}

kibana_install:
  pkg.installed:
    - name: kibana
    - fromrepo: symphony_services
    - version: {{ service_kibana_vers }}