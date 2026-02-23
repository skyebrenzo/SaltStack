{% from 'common/env_vars.sls' import hostname,domain,stype %}

{% set user = 'mongod' %}
{% set group = 'mongod' %}

{% set bin_dir = '/data/bin' %}
{% set dump_dir = '/data/backups/mongo/dump' %}
{% set logs_dir = '/data/logs' %}

{% set backup_log = logs_dir + '/mongo-backup.log' %}
{% set backup_script = 'mongo_backup.sh' %}
{% set mongo_exe = '/opt/mongo/bin/mongo' %}

{% if stype == 'mongo' or 'mongo' in stype %} #{

release_mongo_backup_starting:
  cmd.run:
    - name: echo "starting..."

release_mongo_bin_dir:
  file.directory:
    - name: {{ bin_dir }}
    - mode: 755
    - user: centos
    - group: centos

release_mongo_dump_dir:
  file.directory:
    - name: {{ dump_dir }}
    - mode: 755
    - user: {{ user }}
    - group: {{ group }}
    - makedirs: True

release_mongo_logs_dir:
  file.directory:
    - name: {{ logs_dir }}
    - mode: 755
    - user: centos
    - group: centos
    - makedirs: True

release_mongo_backup_log:
  file.managed:
    - name: {{ backup_log }}
    - mode: 755
    - user: {{ user }}
    - group: {{ group }}

release_mongo_backup_script:
  file.managed:
    - name: {{ bin_dir }}/{{ backup_script }}
    - source: salt://mongo/files/{{ backup_script }}
    - mode: 755
    - user: {{ user }}
    - group: {{ group }}

release_mongo_run_backup:
  cmd.run:
    - name: sh {{ bin_dir }}/{{ backup_script }} > dev/null 2>&1
    - runas: {{ user }}
    - onlyif: |
        [ "{{ hostname }}.{{ domain }}:27017" == $({{ mongo_exe }} $(hostname):27017/maestro --ssl --sslAllowInvalidCertificates --quiet --eval "db.isMaster().primary") ] ||
        [ "{{ hostname }}:27017" == $({{ mongo_exe }} $(hostname):27017/maestro --ssl --sslAllowInvalidCertificates --quiet --eval "db.isMaster().primary") ]

release_mongo_backup_stopping:
  cmd.run:
    - name: echo stopping...

{% endif %} #}
