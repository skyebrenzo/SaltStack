{% from 'common/env_vars.sls' import env,pod_region,pod_defaults,pod_config,hostname,domain %}

{% set user = pillar['ensemble']['rapi']['user'] %}
{% set group = pillar['ensemble']['rapi']['group'] %}
{% set conf_dir = pillar['ensemble']['rapi']['conf_dir'] %}
{% set ldap_ports = pillar['ensemble']['ds']['ldap_port'] %}
{% set ldap_ports = pillar['ensemble']['ds']['ldap_port'] %}
{% set app_name = pillar['ensemble']['rapi']['app_name'] %}


{% set dir_es = salt['pillar.get'](pod_defaults + ':dir:es',  {}) %}
{% set dir_es_config  = salt['pillar.get'](pod_config + ':dir:es', dir_es) %}
{% set dummy_return = dir_es.update(dir_es_config) %}  # cheap merge
