{% from 'common/env_vars.sls' import stype,allinone_ha %}
{% from 'hadoop/inc.sls' import hadoop_install_dir,hbase_install_dir,hadoop_user,hbase_user,ha_namenode %}

{% if stype == 'hmaster' or 'hmaster' in stype %}

{% if ha_namenode %}
{# start all master servers and all regionservers -#}

hbase_master_start_hann:
  cmd.run:
    - name: . ~/.bashrc; {{ hbase_install_dir }}/bin/hbase-daemons.sh start master
    - runas: {{ hbase_user }}

hbase_region_server_start_hann:
  cmd.run:
    - name: . ~/.bashrc; {{ hbase_install_dir }}/bin/hbase-daemons.sh start regionserver
    - runas: {{ hbase_user }}

{% elif allinone_ha %}
{# start single master server and all regionservers -#}

hbase_master_start:
  cmd.run:
    - name: . ~/.bashrc; {{ hbase_install_dir }}/bin/hbase-daemon.sh start master
    - runas: {{ hbase_user }}

hbase_region_server_start:
  cmd.run:
    - name: . ~/.bashrc; {{ hbase_install_dir }}/bin/hbase-daemons.sh start regionserver
    - runas: {{ hbase_user }}

{% else %}

hbase_service_start:
  service.running:
    - name: hbase
    - enable: False
    - full_restart: True

{% endif %}

{% endif %}

fix_empty_state_hbase_start:
  cmd.run:
    - name: /bin/true
    - unless: /bin/true