{% from 'common/env_vars.sls' import stype,allinone_ha %}
{% from 'hadoop/inc.sls' import hadoop_install_dir,hbase_install_dir,hadoop_user,hbase_user %}

{% set hbase_data_dir = '/data/hbase' %}

{% if stype == 'hmaster' or 'hmaster' in stype or 
      stype == 'hslave' or 'hslave' in stype %} #{

{% if allinone_ha %}
{# start hbase master and regionserver on this node #}

hbase_start_node_master:
  cmd.run:
    - name: . ~/.bashrc; {{ hbase_install_dir }}/bin/hbase-daemon.sh start master
    - runas: {{ hbase_user }}

hbase_start_node_region_server:
  cmd.run:
    - name: . ~/.bashrc; {{ hbase_install_dir }}/bin/hbase-daemon.sh --config {{ hbase_data_dir }}/config start regionserver
    - runas: {{ hbase_user }}

{% else %}

hbase_service_start:
  service.running:
    - name: hbase

{% endif %}

{% endif %} #} #stype

fix_empty_state_hadoop_hbase_start_node:
  cmd.run:
    - name: /bin/true
    - unless: /bin/true
