{% from 'common/env_vars.sls' import env,stype,os,hostname,domain,pod_config,
                                     pod_group,public_pod,zk_quorum,user,group %}

{% set zkcli = '/opt/solr/server/scripts/cloud-scripts/zkcli.sh' %}
{% set zkhost = '-zkhost ' + zk_quorum + '/solr' %}

{% set default_allinone = salt['pillar.get'](pod_config + ':allinone', False) %}
{% set default_allinone_ha = salt['pillar.get'](pod_config + ':allinone_ha', False) %}

{% set allinone = salt['grains.get']('allinone', default_allinone) %}
{% set allinone_ha = salt['grains.get']('allinone_ha', default_allinone_ha) %}

{% set kubernetes = salt['grains.get']('kubernetes', default_allinone) %}

{% if allinone or kubernetes %}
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

{% if solr_boot == True %} #{

{% for collection in collections %}

solr_collection_{{ collection }}_core_properties:
  file.managed:
    - name: /data/solr/collections/{{ collection }}/core.properties
    - source: salt://solr/files/core.properties
    - user: {{ user }}
    - group: {{ group }}
    - mode: 644
    - template: jinja
    - defaults:
        name: {{ collection }}
        num_shards: {{ salt['pillar.get'](collection_key + ':' + collection + ':num_shards') }}
        replication_factor: {{ salt['pillar.get'](collection_key + ':' + collection + ':replication_factor') }}

solr_zk_upconfig_{{ collection }}:
  cmd.run:
    - name: {{ zkcli }} {{ zkhost }} -cmd upconfig -confdir conf -confname {{ collection }}
    - cwd:  /data/solr/collections/{{ collection }}/

solr_zk_linkconfig_{{ collection }}:
  cmd.run:
    - name: {{ zkcli }} {{ zkhost }} -cmd linkconfig -collection {{ collection }} -confname {{ collection }}

{% endfor %}

solr_zk_cluster_props:
  cmd.run:
    - name: {{ zkcli }} {{ zkhost }} -cmd putfile /clusterprops.json clusterprops.json
    - cwd: /data/solr/resources/
    - unless: {{ zkcli }} {{ zkhost }} -cmd getfile /clusterprops.json  /dev/null

{% endif %} #}

