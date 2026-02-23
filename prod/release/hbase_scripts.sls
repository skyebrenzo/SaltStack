{% from 'common/env_vars.sls' import hostname,domain,stype %}

{% set utils_dir = '/data/utils' %}
{% set migration_dir = '/data/utils/migration' %}
{% set sbe_dir = '/data/utils/sbe' %}
{% set hbase_boot = salt['grains.get']('hbase_boot', False) %}
{% set run_scripts = 'run_hbase_scripts.sh' %}
{% set current = 'current_hbase.txt' %}
{% set user = 'hbase' %}
{% set group = 'hbase' %}

{% if (stype == 'hmaster' or 'hmaster' in stype) and (hbase_boot == True) %} #{

release_run_hbase_scripts_sh_starting:
  cmd.run:
    - name: echo "Starting..."

release_hbase_utils:
  file.directory:
    - name: {{ utils_dir }}
    - mode: 755

release_hbase_migration:
  file.directory:
    - name: {{ migration_dir }}
    - mode: 755
    - user: {{ user }}
    - group: {{ group }}

release_hbase_sbe:
  file.directory:
    - name: {{ sbe_dir }}
    - mode: 755

release_current_hbase_txt:
  file.managed:
    - name: {{ sbe_dir }}/{{ current }}
    - mode: 755
    - user: {{ user }}
    - group: {{ group }}
    - replace: False

release_run_hbase_scripts_sh:
  file.managed:
    - name: {{ utils_dir }}/{{ run_scripts }}
    - source: salt://release/files/{{ run_scripts }}
    - mode: 755
    - user: {{ user }}
    - group: {{ group }}

release_run_hbase_scripts_sh_run:
  cmd.run:
    - name: source /data/hbase/.bashrc; sh {{ utils_dir }}/{{ run_scripts }};
    - runas: {{ user }}

release_run_hbase_scripts_sh_stopping:
  cmd.run:
    - name: echo stopping...

{% endif %} #}
