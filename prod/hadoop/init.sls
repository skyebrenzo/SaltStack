{% from 'hadoop/inc.sls' import ha_namenode %}

include:
  - hadoop.hadoop_absent
  - hadoop.install
  - hadoop.hadoop_config
  - hadoop.hadoop_start
{% if not ha_namenode %}
  - hadoop.hadoop_wait
  - hadoop.hbase_config
  - hadoop.hbase_start
{% endif %}

