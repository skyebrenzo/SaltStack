{% from 'common/env_vars.sls' import env,stype,os,hostname,domain,allinone,allinone_ha with context %}

{% set backup_dir = pillar['backup']['backup_dir'] %}

{% set user = pillar['backup']['user'] %}
{% set group = pillar['backup']['group'] %}

common_backup_dir_name:
  cmd.run:
    - name: echo backup_dir

common_backup_dir:
  file.directory:
    - name: {{ backup_dir }}
    - user: {{ user }}
    - group: {{ group }}
    - dir_mode: 0777
    - makedirs: True

