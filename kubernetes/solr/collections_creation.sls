{% from 'common/env_vars.sls' import env,stype,os,hostname,domain,pod_config,pod_defaults,pod_group,public_pod %}

{% set solr_vers = salt['pillar.get'](pod_defaults + ':solr_vers', '6.6.4-1.0-2') -%}
{% set solr_vers = salt['pillar.get'](pod_config + ':solr_vers', solr_vers) -%}

{% set pod = salt['grains.get']('pod', '') %}
{% set solr_server = hostname + '.symphony.com' %}

{% set zk_list = salt['grains.get']('zookeepers', '') %}
{% set separator = '.' + domain + ':2181,' %}
{% set zk_quorum = zk_list|join(separator) + '.' + domain + ':2181' %}

{% if solr_vers == "4.10.2-2" %}
{% set zkcli = '/opt/solr/scripts/cloud-scripts/zkcli.sh' %}
{% endif %}
{% if solr_vers == "6.6.4-1.0-2" %}
{% set zkcli = '/opt/solr/server/scripts/cloud-scripts/zkcli.sh' %}
{% endif %}
{% set zkhost = '-zkhost ' + zk_quorum + '/solr' %}

{% set user = pillar['solr']['user'] %}
{% set group = pillar['solr']['group'] %}

{% set default_allinone = salt['pillar.get'](pod_config + ':allinone', False) %}
{% set default_allinone_ha = salt['pillar.get'](pod_config + ':allinone_ha', False) %}

{% set allinone = salt['grains.get']('allinone', default_allinone) %}
{% set allinone_ha = salt['grains.get']('allinone_ha', default_allinone_ha) %}

{% if allinone %}
{% set collections = salt['pillar.get']('solr:collections_single') %}
{% set collection_key = 'solr:collections_single' %}
{% else %}
{% set collections = salt['pillar.get']('solr:collections_multi') %}
{% set collection_key = 'solr:collections_multi' %}
{% endif %}

{% if allinone_ha %}
{% if pod_group == 'qa6' %}
{% set collections = salt['pillar.get']('solr:collections_large_ha') %}
{% set collection_key = 'solr:collections_large_ha' %}
{% else %}
{% set collections = salt['pillar.get']('solr:collections_single_ha') %}
{% set collection_key = 'solr:collections_single_ha' %}
{% endif %}
{% endif %}

{% set solr_boot = salt['grains.get']('solr_boot', False) %}
{% if solr_boot == True %}
{% for collection in collections %}
{% set solr_bin = '/opt/solr/bin/solr' %}
{% set num_shards = salt['pillar.get'](collection_key + ':' + collection + ':num_shards') %}
{% set rep_fac = salt['pillar.get'](collection_key + ':' + collection + ':replication_factor') %}
{% set port = '8883' %}

solr_create_collection_{{ collection }}:
  cmd.run:
    - runas: root
    - name: {{ solr_bin }} create_collection -c {{ collection }} -d /data/solr/collections/{{ collection }}/conf/ -n {{ collection }} -shards {{ num_shards }} -replicationFactor {{ rep_fac }} -p {{ port }} -force
{% endfor %}
{% endif %}
