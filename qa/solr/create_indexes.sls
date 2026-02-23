{% from 'common/env_vars.sls' import old_pod,hostname,domain,pod_defaults, pod_config %}

{% set solr_vers = salt['pillar.get'](pod_defaults + ':solr_vers', '4.10.2-2') -%}                                     
{% set solr_vers = salt['pillar.get'](pod_config + ':solr_vers', solr_vers) -%}                                        


{% set zk_list = salt['grains.get']('zookeepers', '') %}
{% set separator = '.' + domain + ':2181,' %}
{% set zk_quorum = zk_list|join(separator) + '.' + domain + ':2181' %}

{% set wenger_dir = '/data/utils' %}

{% set solr_boot = salt['grains.get']('solr_boot', False) %}

{% if solr_boot == True %} #{

{% if solr_vers == "4.10.2-2" %}

#-------------------------------------------------------------------------------
# clean indexes
#-------------------------------------------------------------------------------
solr_clean_index_people:
  cmd.run:
    - name: curl https://{{ hostname }}.{{ domain }}:8883/solr/directory/update?stream.body=%3Cdelete%3E%3Cquery%3E*:*%3C/query%3E%3C/delete%3E

solr_clean_index_socialmessage:
  cmd.run:
    - name: curl https://{{ hostname }}.{{ domain }}:8883/solr/socialmessage/update?stream.body=%3Cdelete%3E%3Cquery%3E*:*%3C/query%3E%3C/delete%3E

solr_clean_index_room:
  cmd.run:
    - name: curl https://{{ hostname }}.{{ domain }}:8883/solr/room/update?stream.body=%3Cdelete%3E%3Cquery%3E*:*%3C/query%3E%3C/delete%3E


{% endif %}

#-------------------------------------------------------------------------------
# create indexes
#-------------------------------------------------------------------------------
solr_create_index_people:
  cmd.run:
    - name: cd {{ wenger_dir }}; ./sbin/wenger.sh index-rebuilder people
    - env:
      - ENV: {{ old_pod }}
      - ZKADDRESS: {{ zk_quorum }}
      - KEYSTORE: {{ wenger_dir }}/certs/blank.keystore
      - TRUSTSTORE: {{ wenger_dir }}/certs/tomcat.truststore

solr_create_index_socialmessage:
  cmd.run:
    - name: cd {{ wenger_dir }}; ./sbin/wenger.sh index-rebuilder socialmessage
    - env:
      - ENV: {{ old_pod }}
      - ZKADDRESS: {{ zk_quorum }}
      - KEYSTORE: {{ wenger_dir }}/certs/blank.keystore
      - TRUSTSTORE: {{ wenger_dir }}/certs/tomcat.truststore

solr_create_index_room:
  cmd.run:
    - name: cd {{ wenger_dir }}; ./sbin/wenger.sh index-rebuilder room
    - env:
      - ENV: {{ old_pod }}
      - ZKADDRESS: {{ zk_quorum }}
      - KEYSTORE: {{ wenger_dir }}/certs/blank.keystore
      - TRUSTSTORE: {{ wenger_dir }}/certs/tomcat.truststore

solr_create_index_alias:
  cmd.run:
    - name: cd {{ wenger_dir }}; ./sbin/wenger.sh index-rebuilder alias
    - env:
      - ENV: {{ old_pod }}
      - ZKADDRESS: {{ zk_quorum }}
      - KEYSTORE: {{ wenger_dir }}/certs/blank.keystore
      - TRUSTSTORE: {{ wenger_dir }}/certs/tomcat.truststore

{% endif %} #}

