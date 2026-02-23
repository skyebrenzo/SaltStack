{% from 'common/env_vars.sls' import stype,allinone_ha %}
{% from 'hadoop/inc.sls' import hadoop_install_dir,hbase_install_dir,hadoop_user,hbase_user,ha_namenode %}

{% if stype == 'hslave' %}

hbase_master_start:
  cmd.run:
    - name: . ~/.bashrc; {{ hbase_install_dir }}/bin/hbase-daemons.sh start master
    - runas: {{ hbase_user }}

hbase_region_server_start:
  cmd.run:
    - name: . ~/.bashrc; {{ hbase_install_dir }}/bin/hbase-daemons.sh start regionserver
    - runas: {{ hbase_user }}

{% endif %}
