{% from 'common/env_vars.sls' import client_short,env,stype,os,hostname,domain,allinone,allinone_ha,
                                     pod_defaults,pod_config,zk_quorum,pod_name,
                                     default_user,default_group,java %}

{% from 'hadoop/inc.sls'                                import hadoop_install_dir,hbase_install_dir,hbase_replication_enabled %}
{% from 'common/jolokia.sls'                            import jolokia_jar,hbase_master, hbase_region_server -%}
{% from 'infra/security/assets/inc.sls'                 import security_apps_dir %}
{% from 'infra/security/assets/services/tomcat/inc.sls' import truststore_pw, keystore_pw %}

{% set java_home = '/usr/lib/jvm/java' %}
{% set hbase_user = 'hbase' %}
{% set hbase_group = 'hbase' %}

{% set default_hmaster = client_short + '-hbase-master' %}
{% set hmaster = salt['grains.get']('hmaster', default_hmaster) + '.symphony.com' %}

{% set hbase_dir = '/opt/hbase' %}
{% set hadoop_data_dir = '/data/hadoop' %}
{% set hbase_data_dir = '/data/hbase' %}
{% set bin_dir = '/data/bin' %}

{% set hbase_home_dir = '/data/hbase' %}

{% set hbase_rootdir = 'hdfs://' + hmaster + ':9000/hbase' %}

{% set ha_namenode = salt['pillar.get'](pod_config + ':ha_namenode', False) %}

{% if ha_namenode %}
{% set hbase_rootdir = 'hdfs://' + client_short + '/hbase' %}
{% else %}
{% set hbase_rootdir = 'hdfs://' + hmaster + ':9000/hbase' %}
{% endif %}

{% set hbase_debug = salt['grains.get']('hbase_debug', False) %}
{% set hbase_boot = salt['grains.get']('hbase_boot', False) %}

{% set slaves_list = salt['grains.get']('hslaves', '') %}

{% set hbase_heap_size = salt['pillar.get'](pod_config + ':hbase_heap_size', '756') %}


{% if (stype == 'hslave' or 'hslave' in stype) or (stype == 'hmaster' or 'hmaster' in stype) %}
hbase_env:
  file.managed:
    - name: {{ hbase_data_dir }}/config/hbase-env.sh
    - source: salt://hadoop/files/hbase-env.jinja
    - user: {{ hbase_user }}
    - group: {{ hbase_group }}
    - mode: 644
    - template: jinja
    - defaults:
        hbase_data_dir: {{ hbase_data_dir }}
        hbase_debug: {{ hbase_debug }}
        hbase_heap_size: {{ hbase_heap_size }}
        java_home: {{ java_home }}
        truststore_pw: {{ truststore_pw }}

hbase_site:
  file.managed:
    - name: {{ hbase_data_dir }}/config/hbase-site.xml
    - source: salt://hadoop/files/hbase-site.jinja
    - user: {{ hbase_user }}
    - group: {{ hbase_group }}
    - template: jinja
    - defaults:
        hbase_rootdir: {{ hbase_rootdir }}
        zk_quorum: {{ zk_quorum }}
        keystore_pw: {{ keystore_pw }}
        hbase_replication_enabled: {{ hbase_replication_enabled }}

hbase_install_certs:
  file.managed:
    - name: /data/hbase/certs/keystore
    - source: salt://_a_binaries/certs/{{ security_apps_dir }}/tomcat/symphony_self_signed_wildcard.jks
    - user: {{ hbase_user }}
    - group: {{ hbase_group }}
    - dir_mode: 750
    - file_mode: 640

hbase_install_truststore:
  file.managed:
    - name: /data/hbase/certs/symphony_truststore
    - source: salt://_a_binaries/certs/{{ security_apps_dir }}/tomcat/tomcat.truststore
    - user: {{ hbase_user }}
    - group: {{ hbase_group }}
    - dir_mode: 750
    - file_mode: 640

{% endif %}
