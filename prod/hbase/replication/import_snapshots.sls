{% from 'common/env_vars.sls' import env,stype %}
{% from 'hbase/replication/inc.sls' import  hbase_user,hbase_group,hbase_shell,hbase_bin_dir,hbase_user,hbase_import_snapshot_list  %}

{% if stype == 'hmaster' or 'hmaster' in stype %}

hbase_replication_import_snapshots:
 cmd.run:
    # need pipefail option, to trap any errors in pipe not just last command
    # under time pressure else would spike on logging and mulitprocessing with pythonr/ruby/java
    - name: /bin/bash -o pipefail -c '{{ hbase_shell }} {{ hbase_bin_dir }}/import_snapshots.rb | parallel --no-notice'
    - runas: {{ hbase_user }}
    - use_vt: True

{% endif %}
