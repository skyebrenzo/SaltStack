{% from 'common/env_vars.sls' import env,stype,os,hostname,domain,
                                     pod_region,pod_name,repo_base_url,
                                     allinone,allinone_ha,
                                     pod_defaults,pod_config,old_pod,client_short,
                                     cloud_provider  %}
{% from 'elk/env_vars.sls' import elastics %}

{% set install_dir = pillar['elk']['master']['elasticsearch']['install_dir'] %}
{% set conf_dir = pillar['elk']['master']['elasticsearch']['conf_dir'] %}
{% set data_dir = pillar['elk']['master']['elasticsearch']['data_dir'] %}
{% set log_dir = pillar['elk']['master']['elasticsearch']['log_dir'] %}
{% set template_dir = pillar['elk']['master']['elasticsearch']['template_dir'] %}
{% set backup_dir = pillar['elk']['master']['elasticsearch']['backup_dir'] %}
{% set kopf_plugin_tgz = 'kopf-1.6.1.tgz' %}
{% set cloud_aws_plugin_zip = 'elasticsearch-cloud-aws-2.6.0.zip' %}

{% set auto_create_index = salt['grains.get']('auto_create_index', '"true"') %}

{% set user = pillar['elk']['master']['elasticsearch']['user'] %}
{% set group = pillar['elk']['master']['elasticsearch']['group'] %}

{% set aws_access_key =
          salt['pillar.get'](pod_config + ':access_keys:' + pod_name + '-elk' + ':access_key') %}
{% if not aws_access_key %}
{% set aws_access_key =
          salt['pillar.get'](pod_config + ':access_keys:' + client_short + '-elk' + ':access_key') %}
{% endif %}

{% set aws_secret_key =
          salt['pillar.get'](pod_config + ':access_keys:' + pod_name + '-elk' + ':secret_access_key') %}
{% if not aws_secret_key %}
{% set aws_secret_key =
          salt['pillar.get'](pod_config + ':access_keys:' + client_short + '-elk' + ':secret_access_key') %}
{% endif %}

{% set is_es_master = salt['grains.get']('is_es_master', False) %}
{% set is_es_node = salt['grains.get']('is_es_node', True) %}

# set cluster name in elasticsearch.yml
{% set legacy_es_elb_clustername = salt['pillar.get'](pod_config + ':legacy_es_elb_clustername', False) %}
{% if legacy_es_elb_clustername %}
{% set elb_external = salt['grains.get']('elb_external', old_pod) %}
{% set clustername = elb_external %}
{% else %}
{% set clustername = pod_name %}
{% endif %}

# grain override for clustername in elasticsearch.yml
{% set elk_clustername = salt['grains.get']('elk_clustername', False) %}
{% if elk_clustername %}
{% set clustername = elk_clustername %}
{% endif %}

# grain override for ec2.tag.name in elasticsearch.yml
{% set elk_tagname = salt['grains.get']('elk_tagname', False) %}
{% if elk_tagname %}
{% set ec2tagname = elk_tagname %}
{% else %}
{% set ec2tagname = clustername %}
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

# ==================================================================
# Directory Elasticsearch Cluster
# ==================================================================
{% set directory_elasticsearch = salt['grains.get']('directory_elasticsearch', False) %}

{% set is_vm = salt['grains.get']('is_vm', False) %}

{# TODO: this is insecure: the key will get output to stdout and logs #}
{#
elk_elasticsearch_test1:
  cmd.run:
    - name: echo aws_access_key {{ aws_access_key }}
-#}

{# TODO: fix at rpm level #}
elk_config_symlink:
    file.symlink:
      - name: {{ install_dir }}/config
      - target: {{ conf_dir }}

elk_plugin_elasticsearch_kopf_uninstall_old_version:
    cmd.run:
      - name: {{ install_dir }}/bin/plugin --remove kopf
      - runas: {{ user }}

# as of 2018, elasticsearch-kopf v1.6.1 is no longer downloadable
# so, we must install via tarball from repo.symphony.com (see below)
#elk_plugin_elasticsearch_kopf:
#    cmd.run:
#      - name: {{ install_dir }}/bin/plugin -install lmenezes/elasticsearch-kopf/v1.6.1
#      - runas: {{ user }}
#      - unless:  test -d {{ install_dir }}/plugins/kopf
#
# When building a POD - https://perzoinc.atlassian.net/browse/ESDS-1259 - facing issue with installing cloud plugin, which is not supporting now. So manually installing this plugin.

{% if not is_vm %}
elk_plugin_elasticsearch_cloud_aws_uninstall_old_version:
    cmd.run:
      - name: {{ install_dir }}/bin/plugin --remove cloud-aws
      - runas: {{ user }}

elk_elasticsearch_aws_cloud_plugin_dir:
  file.directory:
    - name: {{ install_dir }}/plugins/cloud-aws
    - user: {{ user }}
    - group: {{ group }}
    - dir_mode: 0750
    - recurse:
      - user
      - group

elk_plugin_elasticsearch_cloud_aws:
  cmd.run:
    - name: wget --no-check-certificate -O {{ cloud_aws_plugin_zip }} '{{ repo_base_url }}/artifactory/services/elasticsearch/elasticsearch/plugins/{{ cloud_aws_plugin_zip }}'
    - cwd: {{ install_dir }}/plugins/cloud-aws
    - runas: {{ user }}
    - unless: test -f {{ install_dir }}/plugins/cloud-aws/{{ cloud_aws_plugin_zip }}

elk_plugin_elasticsearch_cloud_unzip:
  cmd.run:
    - name: unzip {{ cloud_aws_plugin_zip }}
    - cwd: {{ install_dir }}/plugins/cloud-aws
    - runas: {{ user }}
{% endif %}

elk_plugin_elasticsearch_kopf_tgz:
  cmd.run:
    - name: wget --no-check-certificate -O {{ kopf_plugin_tgz }} '{{ repo_base_url }}/artifactory/services/elasticsearch/elasticsearch/plugins/{{ kopf_plugin_tgz }}'
    - cwd: {{ install_dir }}/plugins
    - runas: {{ user }}
    - unless: test -f {{ install_dir }}/plugins/{{ kopf_plugin_tgz }}

elk_plugin_elasticsearch_kopf_untar:
  cmd.run:
    - name: tar -xvzf {{ kopf_plugin_tgz }}
    - cwd: {{ install_dir }}/plugins
    - runas: {{ user }}

elk_elasticsearch_log_dir:
  file.directory:
    - name: {{ log_dir }}
    - user: {{ user }}
    - group: {{ group }}
    - dir_mode: 0750
    - recurse:
      - user
      - group


elk_elasticsearch_data_dir:
  file.directory:
    - name: {{ data_dir }}
    - user: {{ user }}
    - group: {{ group }}
    - dir_mode: 0750
    - recurse:
      - user
      - group


elk_elasticsearch_scripts_dir:
  file.directory:
    - name: {{ conf_dir }}/scripts
    - user: {{ user }}
    - group: {{ group }}
    - dir_mode: 0750
    - recurse:
      - user
      - group

elk_elasticsearch_template:
  file.recurse:
    - name: {{ template_dir }}
    - source: salt://elk/files/es_templates
    - user: {{ user }}
    - group: {{ group }}
    - dir_mode: 0750
    - file_mode: 0440
    - include_empty: True
    - listen_in:
        - service: elasticsearch

elk_elasticsearch_backup_dir:
  file.directory:
    - name: {{ backup_dir }}
    - user: {{ user }}
    - group: {{ group }}
    - dir_mode: 0750
    - makedirs: True
    - recurse:
      - user
      - group

elk_elasticsearch_yml:
  file.managed:
    - name: {{ conf_dir }}/elasticsearch.yml
    - source: salt://elk/files/elasticsearch.jinja
    - user: {{ user }}
    - group: {{ group }}
    - mode: 0640
    - template: jinja
    - defaults:
        clustername: 'HSBC-NA-PROD-CHAT-GLB-2-TEST'
        data_dir: {{ data_dir }}
        log_dir: {{ log_dir }}
        hostname: {{ grains['host'] }}
        region: {{ grains['ec2']['region'] }}
        rack_id:  {{ grains['ec2']['availability_zone'] }}
        aws_access_key: {{ aws_access_key }}
        aws_secret_key: {{ aws_secret_key }}
        is_master: {{ is_es_master }}
        is_data_node: {{ is_es_node }}
        allinone: {{ allinone }}
        allinone_ha: {{ allinone_ha }}
        is_vm: {{ is_vm }}
        cloud_provider: {{ cloud_provider }}
        elastics: {{ elastics }}
        auto_create_index: {{ auto_create_index }}
        ec2tagname: 'hsbc-na-test-glb-2'
        directory_elasticsearch: {{ directory_elasticsearch }}
    - listen_in:
        - service: elasticsearch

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
    - listen_in:
        - service: elasticsearch

{% if stype == "directory-elk" %}
elk_elasticsearch_scripts:
  file.managed:
    - name: {{ conf_dir }}/scripts/profile-score.groovy
    - source: salt://elk/elasticsearch/files/profile-score.groovy
    - user: {{ user }}
    - group: {{ group }}
    - mode: 0440
    - template: jinja
    - listen_in:
        - service: elasticsearch
{% endif %}

elk_elasticsearch_service_conf:
  file.managed:
    - name: /etc/systemd/system/elasticsearch.service
    - source: salt://elk/files/elasticsearch_service.jinja
    - user: {{ user }}
    - group: {{ group }}
    - mode: 0644
    - template: jinja
    - defaults:
        install_dir: {{ install_dir }}
        environment_props: {{ conf_dir }}/environment.properties

elk_elasticserch_service:
  service.running:
    - name: elasticsearch
    - enable: False
    - full_restart: True
