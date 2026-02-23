{% from 'common/env_vars.sls' import stype %}

{% set user = 'mongod' %}
{% set group = 'mongod' %}

{% set bin_dir = '/data/bin' %}
{% set dump_dir = '/data/backups/mongo/dump' %}
{% set logs_dir = '/data/logs' %}

{% set backup_log = logs_dir + '/mongo-backup.log' %}
{% set backup_script = 'mongo_backup.py' %}

mongo_backup_script:
  file.managed:
    - name: {{ bin_dir }}/{{ backup_script }}
    - source: salt://mongo/files/{{ backup_script }}
    - mode: 755
    - user: {{ user }}
    - group: {{ group }}

install_pymongo:
  pkg.installed:
    - name: python-pymongo
    - version: 2.5.2-5.el7

include:
  - mongo.mongo_crontab
