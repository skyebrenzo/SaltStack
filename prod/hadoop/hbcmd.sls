{% from 'common/env_vars.sls' import env,stype %}
{% from 'hadoop/inc.sls' import hbase_user,hbase_group %}

{% set bin_dir = '/data/bin' %}

{% if (stype == 'hmaster' or 'hmaster' in stype) or
      (stype == 'hslave' or 'hslave' in stype) %}

hbcmd_pexpect:
  pkg:
    - name: pexpect
    - latest

hbcmd_py:
  file.managed:
    - name: {{ bin_dir }}/hbcmd.py
    - source: salt://hadoop/files/hbcmd.py
    - user: {{ hbase_user }}
    - group: {{ hbase_group }}
    - mode: 755

hbase_snapshot_all_sh:
  file.managed:
    - name: {{ bin_dir }}/hbase_snapshot_all.sh
    - source: salt://hadoop/files/hbase_snapshot_all.sh
    - user: {{ hbase_user }}
    - group: {{ hbase_group }}
    - mode: 755

{% endif %}
