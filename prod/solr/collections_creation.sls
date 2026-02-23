{% from 'common/env_vars.sls' import env,stype,os,hostname,domain,pod_config,pod_defaults,pod_group,public_pod,zk_quorum %}

{% set solr_vers = salt['pillar.get'](pod_defaults + ':solr_vers', '4.10.2-2') -%}
{% set solr_vers = salt['pillar.get'](pod_config + ':solr_vers', solr_vers) -%}

{% set pod = salt['grains.get']('pod', '') %}
{% set solr_server = hostname + '.symphony.com' %}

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
{% set collections = salt['pillar.get']('solr:collections_single_ha') %}
{% set collection_key = 'solr:collections_single_ha' %}
{% endif %}

{% set solr_boot = salt['grains.get']('solr_boot', False) %}
{% if solr_boot == True %}

{% set solr_nodes = salt['pillar.get'](pod_config + ':services:solr') %}
{% set nodeset = solr_nodes|join(('.' + domain + ':8883_solr,')) %}

{% if nodeset %}
{% set nodeset = nodeset + '.' + domain + ':8883_solr' %}
{% endif %}

{% set rep_fac = solr_nodes|length %}

{% set num_shards = salt['pillar.get'](pod_defaults + ':solr_num_shards', '1') -%}
{% set num_shards = salt['pillar.get'](pod_config + ':solr_num_shards', num_shards) -%}

{% for collection in collections %}

solr_create_collection_{{ collection }}:
  cmd.run:
    - runas: solr
    - name: curl -k 'https://{{ hostname }}.{{ domain }}:8883/solr/admin/collections?action=CREATE&name={{ collection }}&numShards={{ num_shards }}&createNodeSet={{ nodeset }}&replicationFactor={{ rep_fac }}&collection.configName={{ collection }}'
{% endfor %}
{% endif %}
