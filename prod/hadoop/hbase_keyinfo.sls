{#
 # Description
 #  - this state uses wenger to bootstrap the following tables in hbase:
 #  - symphony-keystore-accountkeys-info
 #  - symphony-keystore-contentkeys-info
-#}

{% from 'common/env_vars.sls' import env,pod_defaults,pod_config,zk_quorum %}

{% set wenger_user = user %}
{% set wenger_group = group %}
{% set wenger_dir = '/data/utils' %}

{% set hbase_boot = salt['grains.get']('hbase_boot', False) %}

{% set hbase_data_dir = '/data/hbase' %}
{% set hbase_user = 'hbase' %}
{% set hbase_group = 'hbase' %}

{% if hbase_boot == True %}

hbase_keyinfo_test1:
  cmd.run:
    - name: echo "running wenger key-info-injector..."

hbase_keyinfo:
  cmd.run:
    - name: ./sbin/wenger.sh key-info-injector
    - cwd: {{ wenger_dir }}
    - env:
      - ZKADDRESS: {{ zk_quorum }}
      - KEYSTORE: {{ wenger_dir }}/certs/blank.keystore
      - TRUSTSTORE: {{ wenger_dir }}/certs/tomcat.truststore
 
{% endif %}

