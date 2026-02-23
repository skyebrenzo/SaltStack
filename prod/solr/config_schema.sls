{% from 'common/env_vars.sls' import pod_defaults, pod_config %}

{% set solr_vers = salt['pillar.get'](pod_defaults + ':solr_vers', '4.10.2-2') -%}                                     
{% set solr_vers = salt['pillar.get'](pod_config + ':solr_vers', solr_vers) -%}                                        

{% if solr_vers == "4.10.2-2" %}
{%set solrconfig = "solr.solrconfig" %}
{%set schema_socialmessage = "solr.socialmessage.schema" %}
{%set schema_directory = "solr.directory.schema" %}
{%set schema_room = "solr.room.schema" %}
{% endif %}

{% if solr_vers == "6.6.4-2" %}
{%set solrconfig_socialmessage = "solr6.socialmessage.solrconfig" %}
{%set solrconfig_directory = "solr6.directory.solrconfig" %}
{%set solrconfig_room = "solr6.room.solrconfig" %}
{%set schema_socialmessage = "solr6.socialmessage.schema" %}
{%set schema_directory = "solr6.directory.schema" %}
{%set schema_room = "solr6.room.schema" %}
{% endif %}

{% set user = 'solr' %}
{% set group = 'solr' %}

solr_socialmessage_config:
  file.managed:
    - name: /data/solr/collections/socialmessage/conf/solrconfig.xml
{% if solr_vers == "4.10.2-2" %}
    - source: salt://solr/files/{{ solrconfig }}.xml
{% elif solr_vers == "6.6.4-2" %}
    - source: salt://solr/files/{{ solrconfig_socialmessage }}.xml
{% endif %}
    - backup: True
    - user: {{ user }}
    - group: {{ group }}
    - mode: 644

solr_room_config:
  file.managed:
    - name: /data/solr/collections/room/conf/solrconfig.xml
{% if solr_vers == "4.10.2-2" %}
    - source: salt://solr/files/{{ solrconfig }}.xml
{% elif solr_vers == "6.6.4-2" %}
    - source: salt://solr/files/{{ solrconfig_room }}.xml
{% endif %}
    - backup: True
    - user: {{ user }}
    - group: {{ group }}
    - mode: 644

solr_directory_config:
  file.managed:
    - name: /data/solr/collections/directory/conf/solrconfig.xml
{% if solr_vers == "4.10.2-2" %}
    - source: salt://solr/files/{{ solrconfig }}.xml
{% elif solr_vers == "6.6.4-2" %}
    - source: salt://solr/files/{{ solrconfig_directory }}.xml
{% endif %}
    - backup: True
    - user: {{ user }}
    - group: {{ group }}
    - mode: 644

solr_socialmessage_schema:
  file.managed:
    - name: /data/solr/collections/socialmessage/conf/schema.xml
    - source: salt://solr/files/{{ schema_socialmessage }}.xml
    - backup: True
    - user: {{ user }}
    - group: {{ group }}
    - mode: 644

solr_directory_schema:
  file.managed:
    - name: /data/solr/collections/directory/conf/schema.xml
    - source: salt://solr/files/{{ schema_directory }}.xml
    - backup: True
    - user: {{ user }}
    - group: {{ group }}
    - mode: 644

solr_room_schema:
  file.managed:
    - name: /data/solr/collections/room/conf/schema.xml
    - source: salt://solr/files/{{ schema_room }}.xml
    - backup: True
    - user: {{ user }}
    - group: {{ group }}
    - mode: 644