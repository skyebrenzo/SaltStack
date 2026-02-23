{% from 'common/env_vars.sls' import stype,allinone_ha %}
{% from 'hadoop/inc.sls' import hadoop_install_dir,hbase_install_dir,hadoop_user,hbase_user %}

{% if stype == 'hslave' %}

hbase_region_server_stop:
  cmd.run:
    - name: . ~/.bashrc; ps -fu hbase | grep -v grep | egrep -e 'java -Dproc_regionserver' | awk '{print $2}' | xargs kill -9 2> /dev/null
    - runas: {{ hbase_user }}

hbase_master_stop:
  cmd.run:
    - name: . ~/.bashrc; ps -fu hbase | grep -v grep | egrep -e 'java -Dproc_master' | awk '{print $2}' | xargs kill -9 2> /dev/null
    - runas: {{ hbase_user }}

{% endif %}
