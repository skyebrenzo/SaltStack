{% from 'common/env_vars.sls' import env,stype,os,hostname,domain,user,group with context %}
{% from 'hadoop/inc.sls' import hbase_install_dir %}

{% set hbase_boot = salt['grains.get']('hbase_boot', False) %}

{% set hbase_data_dir = '/data/hbase' %}
{% set hbase_user = 'hbase' %}
{% set hbase_group = 'hbase' %}

{% if hbase_boot == True %} #{

release_hbase_create_tables_sh:
  file.managed:
    - name: {{ hbase_data_dir }}/hbase_migration_tables.sh
    - source: salt://release/files/hbase_migration_tables.sh
    - user: {{ hbase_user }}
    - group: {{ hbase_group }}
    - mode: 755

release_hbase_create_tables:
  cmd.run:
    - name: cd {{ hbase_data_dir }}; cat hbase_migration_tables.sh | {{ hbase_install_dir }}/bin/hbase shell
    - runas: {{ hbase_user }}

{% endif %} #}

