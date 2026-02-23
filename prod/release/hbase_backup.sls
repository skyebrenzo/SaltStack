{% from 'common/env_vars.sls' import stype %}

{% set user = 'hbase' %}
{% set group = 'hbase' %}

release_hbase_backup_starting:
  cmd.run:
    - name: echo "starting..."

release_bin_dir:
  file.directory:
    - name: /data/bin
    - mode: 755

release_hbase_backup_script:
  file.managed:
    - name: /data/bin/hbase_backup.sh
    - source: salt://hadoop/files/hbase_backup.sh
    - mode: 755
    - user: {{ user }}
    - group: {{ group }}


{% if stype == 'hmaster' or 'hmaster' in stype %}

release_hbase_backup:
  cmd.run:
    - name: /data/bin/hbase_backup.sh hdfs /backups/hbase > /tmp/hbase_backup.out 2>&1
    - runas: {{ user }}

{% endif %}

release_hbase_backup_stopping:
  cmd.run:
    - name: echo stopping...

