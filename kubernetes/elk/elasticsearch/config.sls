{% from 'common/env_vars.sls' import env,stype,os,hostname,domain,
                                     pod_region,pod_name,
                                     allinone,allinone_ha,
                                     pod_defaults,pod_config,client_short,
                                     cloud_provider  %}

{% set install_dir = pillar['elk']['master']['elasticsearch']['install_dir'] %}
{% set conf_dir = pillar['elk']['master']['elasticsearch']['conf_dir'] %}
{% set data_dir = pillar['elk']['master']['elasticsearch']['data_dir'] %}
{% set log_dir = pillar['elk']['master']['elasticsearch']['log_dir'] %}
{% set template_dir = pillar['elk']['master']['elasticsearch']['template_dir'] %}
{% set backup_dir = pillar['elk']['master']['elasticsearch']['backup_dir'] %}

{% set user = pillar['elk']['master']['elasticsearch']['user'] %}
{% set group = pillar['elk']['master']['elasticsearch']['group'] %}

{% set is_es_master = salt['grains.get']('is_es_master', False) %}
{% set is_es_node = salt['grains.get']('is_es_node', True) %}

{% set legacy_es_elb_clustername = salt['pillar.get'](pod_config + ':legacy_es_elb_clustername', False) %}
{% if legacy_es_elb_clustername %}
{% set elb_external = salt['grains.get']('elb_external', old_pod) %}
{% set clustername = elb_external %}
{% else %}
{% set clustername = pod_name %}
{% endif %}

# ==================================================================
# Get the Heap Size
# ==================================================================
{% set es_heap_size = salt['grains.get']('es_heap_size') %}
{% if es_heap_size is not defined or es_heap_size == '' %}
{% set es_heap_size = salt['pillar.get'](pod_config + ':es_heap_size') %}
{% endif %}
{% if es_heap_size is not defined or es_heap_size == '' %}
{% set es_heap_size = salt['pillar.get'](pod_defaults + ':es_heap_size', '1g') %}
{% endif %}

{% set is_vm = salt['grains.get']('is_vm', False) %}

{# TODO: fix at rpm level #}
elk_config_symlink:
    file.symlink:
      - name: {{ install_dir }}/config
      - target: {{ conf_dir }}

elk_elasticsearch_log_dir:
  file.directory:
    - name: {{ log_dir }}
    - user: {{ user }}
    - group: {{ group }}
    - dir_mode: 0750

elk_elasticsearch_data_dir:
  file.directory:
    - name: {{ data_dir }}
    - user: {{ user }}
    - group: {{ group }}
    - dir_mode: 0750

elk_elasticsearch_template:
  file.recurse:
    - name: {{ template_dir }}
    - source: salt://elk/files/es_templates
    - user: {{ user }}
    - group: {{ group }}
    - dir_mode: 0750
    - file_mode: 0440
    - include_empty: True

elk_elasticsearch_backup_dir:
  file.directory:
    - name: {{ backup_dir }}
    - user: {{ user }}
    - group: {{ group }}
    - dir_mode: 0750
    - makedirs: True

elk_elasticsearch_yml:
  file.managed:
    - name: {{ conf_dir }}/elasticsearch.yml
    - source: salt://elk/files/elasticsearch.jinja
    - user: {{ user }}
    - group: {{ group }}
    - mode: 0640
    - template: jinja
    - defaults:
        clustername: {{ clustername }}
        data_dir: {{ data_dir }}
        log_dir: {{ log_dir }}
        is_master: {{ is_es_master }}
        is_data_node: {{ is_es_node }}

elk_elasticsearch_properties:
  file.managed:
    - name: {{ conf_dir }}/environment.properties
    - source: salt://elk/files/elasticsearch.properties
    - user: {{ user }}
    - group: {{ group }}
    - mode: 0440
    - template: jinja
    - defaults:
        es_heap_size: {{ es_heap_size }}


{# NOTE: elasticsearch may require a restart after these states have run #}

