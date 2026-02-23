{% from 'common/env_vars.sls' import env,stype %}
{% from 'hadoop/inc.sls' import hbase_replication_enabled %}

{% if ('hmaster' in stype or 'hslave' in stype) and hbase_replication_enabled == True %}
include:
  - hbase.patches.HBASE-11658.install
  - hbase.replication.install
{% endif %}
