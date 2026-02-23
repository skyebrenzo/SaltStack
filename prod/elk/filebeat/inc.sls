{% from 'common/env_vars.sls' import domain,env,pod_name,pod_eid,pod_defaults,pod_config %}

#get version
{% set filebeat_version = salt['pillar.get'](pod_defaults + ':filebeat:version', 'latest') %}
{% set filebeat_version = salt['pillar.get'](pod_name + ':filebeat:version', filebeat_version) %}

#get collector cluster
{% set collector_root = "collector-cluster.%s.symphony.com:5504" % env -%}
{% set collector_cluster = salt['pillar.get'](pod_defaults + ':filebeat:collector_cluster', collector_root) %}

#regular logs
{% set input_list = salt['pillar.get'](pod_defaults + ':filebeat:inputs', {}) %}
{% set input_list = salt['pillar.get'](pod_config + ':filebeat:inputs', input_list) %}

#metrics logs
{% set input_list_json = salt['pillar.get'](pod_defaults + ':filebeat:inputs_json', {}) %}
{% set input_list_json = salt['pillar.get'](pod_config + ':filebeat:inputs_json', input_list_json) %}

#gz logs
{% set input_list_gz = salt['pillar.get'](pod_defaults + ':filebeat:inputs_gz', {}) %}
{% set input_list_gz = salt['pillar.get'](pod_config + ':filebeat:inputs_gz', input_list_gz) %}

#custom logs
{% set input_dict_cust = salt['pillar.get'](pod_config + ':filebeat:inputs_dict_cust', False) %}
