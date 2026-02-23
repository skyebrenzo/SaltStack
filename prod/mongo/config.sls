{% from 'common/env_vars.sls'                           import default_user,default_group,stype,pod_config,pod_defaults %}
{% from 'infra/security/assets/inc.sls'                 import security_apps_dir %}

{% set user = pillar['mongo']['user'] %}
{% set group = pillar['mongo']['group'] %}

{% set bin_dir = '/data/bin' %}
{% set backups_dir = '/data/backups' %}
{% set dump_dir = '/data/backups/mongo/dump' %}
{% set logs_dir = '/data/logs' %}

{% set backup_log = logs_dir + '/mongo-backup.log' %}
{% set backup_script = 'mongo_backup.py' %}
{% set use_vault = salt['pillar.get'](pod_defaults + ':vault:enable:mongo', False) %}

{% if stype == 'mongo' or 'mongo' in stype %}

mongo_config:
  file.managed:
    - name: /data/mongo/config/mongod.conf
    - user: {{ user }}
    - group: {{ group }}
    - mode: 640
    - makedirs: True
    - contents: |
        dbpath=/data/mongo/data
        logpath=/data/mongo/logs/mongo.log
        logappend = true
        sslMode = requireSSL
        sslPEMKeyFile = /data/mongo/certs/mongodb.pem
        sslCAFile = /data/mongo/certs/mongoCA.pem
        sslWeakCertificateValidation=true
        replSet=rs0
        rest=true

# ==========================================================
# Certs & Keystores
# ==========================================================
include:
  - infra.security.assets.inc
  {% if use_vault %}
  - mongo.config_certs_vault
  {% else %}
  - mongo.config_certs
  {% endif %}

## ==========================================================
## Certs
## ==========================================================

mongo_dir_perms:
  file.directory:
    - name: /data/mongo
    - user: {{ user }}
    - group: {{ group }}
    - recurse:
        - user
        - group

mongo_bin_dir:
  file.directory:
    - name: {{ bin_dir }}
    - mode: 755
    - user: {{ default_user }}
    - group: {{ default_group }}

mongo_backups_dir:
  file.directory:
    - name: {{ backups_dir }}
    - user: {{ default_user }}
    - group: {{ default_group }}
    - dir_mode: 777
    - recurse:
      - user
      - group

mongo_dump_dir:
  file.directory:
    - name: {{ dump_dir }}
    - mode: 750
    - user: {{ user }}
    - group: {{ group }}
    - makedirs: True
    - recurse:
      - user
      - group

mongo_logs_dir:
  file.directory:
    - name: {{ logs_dir }}
    - mode: 750
    - user: {{ user }}
    - group: {{ group }}
    - makedirs: True
    - recurse: 
      - user
      - group

mongo_logrotate:
  file.managed:
    - name: /etc/logrotate.d/mongo
    - source: salt://mongo/files/logrotate_mongo
    - user: root
    - group: root
    - mode: 0644
    - template: jinja
    - defaults:
        logs: /data/mongo/logs/mongo.log
        user: {{ user }}
        group: {{ group }}

mongo_backup_log:
  file.managed:
    - name: {{ backup_log }}
    - mode: 750
    - user: {{ user }}
    - group: {{ group }}
    - recurse:
      - user
      - group

mongo_backup_script:
  file.managed:
    - name: {{ bin_dir }}/{{ backup_script }}
    - source: salt://mongo/files/{{ backup_script }}
    - mode: 750
    - user: {{ user }}
    - group: {{ group }}

mongo_service_conf:
  file.managed:
    - name: /etc/systemd/system/mongod.service
    - source: salt://mongo/files/mongod_service.jinja
    - user: {{ user }}
    - group: {{ group }}
    - mode: 0644
    - template: jinja

{% endif %}

