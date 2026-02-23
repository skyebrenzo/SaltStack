{% from 'common/env_vars.sls' import old_pod,hostname,domain,public_pod,
                                     allinone, allinone_ha %}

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

{% set cluster_status_data_file = '/tmp/solr_cluster_status.xml' %}

solr_decom_node_pretty_xml_sh:
  file.managed:
    - name: /data/bin/pretty_xml.sh
    - source: salt://bin/pretty_xml.sh
    - mode: 755

solr_decom_node_bin_dir:
  file.directory:
    - name: /opt/solr/bin
    - owner: {{ user }}
    - group: {{ group }}
    - mode: 775

solr_decom_node_exe:
  file.managed:
    - name: /opt/solr/bin/decom_solr_node.py
    - source: salt://solr/files/decom_solr_node.py
    - owner: {{ user }}
    - group: {{ group }}
    - mode: 750

solr_decom_node_cluster_status:
  cmd.run:
    - name: curl -k 'https://{{ hostname }}.{{ domain }}:8883/solr/admin/collections?action=CLUSTERSTATUS' | /data/bin/pretty_xml.sh > {{ cluster_status_data_file }}

solr_decom_node:
  cmd.run:
    - name: /opt/solr/bin/decom_solr_node.py {{ hostname }} {{ cluster_status_data_file }}

