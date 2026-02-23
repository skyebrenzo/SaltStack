{% from 'common/env_vars.sls' import env,stype %}
{% from 'hbase/replication/inc.sls' import hbase_user,hbase_shell %}

{% if stype == 'hmaster' or 'hmaster' in stype %}

# we do not use disable_all because it does not pass on exception errors to salt
hbase_replication_disable_all_tables:
  cmd.run:
    - name: echo 'list.each {|t| disable t}' | {{ hbase_shell }}
    - runas: {{ hbase_user }}

{% endif %}
