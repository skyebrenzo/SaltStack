{% from 'common/env_vars.sls' import old_pod,hostname,domain,public_pod,
                                     allinone, allinone_ha, pod_config, pod_defaults %}

{% set solr_vers = salt['pillar.get'](pod_defaults + ':solr_vers', '4.10.2-2') -%}                                     
{% set solr_vers = salt['pillar.get'](pod_config + ':solr_vers', solr_vers) -%}

{% set user = 'solr' %}
{% set group = 'solr' %}

{% if allinone %}
{% set collections = salt['pillar.get']('solr:collections_single') %}
{% set collection_key = 'solr:collections_single' %}
{% else %}
{% set collections = salt['pillar.get']('solr:collections_multi') %}
{% set collection_key = 'solr:collections_multi' %}
{% endif %}

{% if allinone_ha %}
{% if old_pod == 'qa6' or old_pod == 'pubmy' or public_pod == True %}
{% set collections = salt['pillar.get']('solr:collections_large_ha') %}
{% set collection_key = 'solr:collections_large_ha' %}
{% else %}
{% set collections = salt['pillar.get']('solr:collections_single_ha') %}
{% set collection_key = 'solr:collections_single_ha' %}
{% endif %}
{% endif %}

{% for collection in collections %}

solr_core_reload_{{ collection }}:
  cmd.run:
    {% if solr_vers == "4.10.2-2" %}
    - name: curl -k 'https://{{ hostname }}.{{ domain }}:8883/solr/admin/cores?action=RELOAD&core={{ collection }}'
    {% elif solr_vers == "6.6.4-2" %}
    - name: curl -k 'https://{{ hostname }}.{{ domain }}:8883/solr/admin/collections?action=RELOAD&name={{ collection }}&wt=json'
    {% endif %}

{% endfor %}