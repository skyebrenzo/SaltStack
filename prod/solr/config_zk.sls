{% from 'common/env_vars.sls' import env,stype,os,hostname,pod_defaults, domain,pod_config,pod_group,public_pod,zk_quorum%}
                                                  
{% set solr_vers = salt['pillar.get'](pod_defaults + ':solr_vers', '4.10.2-2') -%}                                     
{% set solr_vers = salt['pillar.get'](pod_config + ':solr_vers', solr_vers) -%}                                        
                                                                                                                       
    
{% set pod = salt['grains.get']('pod', '') %}
{% set solr_server = hostname + '.symphony.com' %}


{% if solr_vers == "4.10.2-2" %}
{% set zkcli = '/opt/solr/scripts/cloud-scripts/zkcli.sh' %}
{% endif %}
{% if solr_vers == "6.6.4-2" %}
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

{% if solr_boot == True %} #{

solr_exec_perm:
    cmd.run:
        - name: chmod +x {{ zkcli }}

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
    - onlyif: {{ zkcli }} {{ zkhost }} -cmd list > /dev/null 2>&1

solr_zk_linkconfig_{{ collection }}:
  cmd.run:
    - name: {{ zkcli }} {{ zkhost }} -cmd linkconfig -collection {{ collection }} -confname {{ collection }}
    - onlyif: {{ zkcli }} {{ zkhost }} -cmd list > /dev/null 2>&1

{% endfor %}

solr_zk_cluster_props:
  cmd.run:
    - name: {{ zkcli }} {{ zkhost }} -cmd putfile /clusterprops.json clusterprops.json
    - cwd: /data/solr/resources/
    - onlyif: {{ zkcli }} {{ zkhost }} -cmd list > /dev/null 2>&1
    - unless: {{ zkcli }} {{ zkhost }} -cmd getfile /clusterprops.json  /dev/null

{% endif %} #}

