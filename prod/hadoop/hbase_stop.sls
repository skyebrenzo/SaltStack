{% from 'common/env_vars.sls' import stype,allinone_ha %}
{% from 'hadoop/inc.sls' import hadoop_install_dir,hbase_install_dir,hadoop_user,hbase_user %}

{% if stype == 'hmaster' or 'hmaster' in stype %}

{% if allinone_ha %}
{# stop all master servers and all regionservers -#}

hbase_region_server_stop:
  cmd.run:
    - name: . ~/.bashrc; {{ hbase_install_dir }}/bin/hbase-daemons.sh stop regionserver
    - runas: {{ hbase_user }}

hbase_region_server_stop_wait:
  cmd.run:
    - name: sleep 60

hbase_master_stop:
  cmd.run:
    - name: . ~/.bashrc; {{ hbase_install_dir }}/bin/hbase-daemons.sh stop master
    - runas: {{ hbase_user }}

{% else %}

hbase_service_stop:
  service.dead:
    - name: hbase

{% endif %}

{% endif %}

fix_empty_state_hadoop_hbase_stop:
  cmd.run:
    - name: /bin/true
    - unless: /bin/true
