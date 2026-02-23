{% from 'common/env_vars.sls' import stype,allinone_ha %}
{% from 'hadoop/inc.sls' import hadoop_install_dir,hbase_install_dir,hadoop_user,hbase_user %}

{% if stype == 'hmaster' or 'hmaster' in stype or
      stype == 'hslave' or 'hslave' in stype %} #{

{% if allinone_ha %}
{# stop hbase master and regionserver on this node #}

hbase_stop_node_region_server:
  cmd.run:
    - name: . ~/.bashrc; {{ hbase_install_dir }}/bin/hbase-daemon.sh stop regionserver
    - runas: {{ hbase_user }}

hbase_stop_node_region_server_wait:
  cmd.run:
    - name: sleep 60

hbase_stop_node_master:
  cmd.run:
    - name: . ~/.bashrc; {{ hbase_install_dir }}/bin/hbase-daemon.sh stop master
    - runas: {{ hbase_user }}

hbase_stop_node_master_wait:
  cmd.run:
    - name: sleep 60

hbase_stop_node_killall_hup:
  cmd.run:
    - name: killall -HUP -u {{ hbase_user }} || true

hbase_stop_node_killall:
  cmd.run:
    - name: sleep 60; killall -u {{ hbase_user }} || true

{% else %}

hbase_service_stop:
  service.dead:
    - name: hbase

{% endif %}

{% endif %} #} #stype

fix_empty_state_hadoop_hbase_stop_node:
  cmd.run:
    - name: /bin/true
    - unless: /bin/true
