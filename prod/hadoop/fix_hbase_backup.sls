{% from 'common/env_vars.sls' import env,stype %}
{% from 'hadoop/inc.sls' import hbase_user,hbase_group %}

{% set bin_dir = '/data/bin' %}

{% if stype == 'hmaster' or 'hmaster' in stype %}

hbase_backup_sh:
  file.managed:
    - name: {{ bin_dir }}/hbase_backup.sh
    - source: salt://hadoop/files/hbase_backup.sh
    - user: {{ hbase_user }}
    - group: {{ hbase_group }}
    - mode: 755

{% endif %}

