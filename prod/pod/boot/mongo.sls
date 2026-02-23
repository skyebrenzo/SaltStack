{% from 'common/env_vars.sls' import env,stype,os,hostname,domain,allinone with context %}

{% set pod = salt['grains.get']('pod', '') %}
{% set mongo_boot = salt['grains.get']('mongo_boot', False) %}
{% set mongo_replicas_list = salt['grains.get']('mongo_replicas') %}
{% if not mongo_replicas_list %}
{% set mongo_replicas_list = [hostname + '.' + domain] %}
{% endif %}

{% set mongo_exe = '/opt/mongo/bin/mongo' %}
{% set user = 'mongod' %}
{% set group = 'mongod' %}

{% if mongo_boot == True %} #{

pod_boot_mongo_dir:
  file.directory:
    - name: /data/bin
    - user: {{ user }}
    - group: {{ group }}
    - dir_mode: 755
    - file_mode: 755
    - recurse:
        - user
        - group
        - mode

pod_boot_mongo_replica_set_js:
  file.managed:
    - name: /data/bin/mongo_replica_set.js
    - source: salt://pod/boot/mongo_replica_set.jinja
    - user: {{ user }}
    - group: {{ group }}
    - mode: 755
    - template: jinja
    - defaults:
        mongo_replicas_list: {{ mongo_replicas_list }}
        domain: {{ domain }}

pod_boot_mongo_replica_set_wait1:
  cmd.run:
    - name: echo '.'; sleep 5; echo '.'; sleep 5; echo '.'; sleep 5

pod_boot_mongo_replica_set_run1:
  cmd.run:
    - name: {{ mongo_exe }} {{ hostname }}.{{ domain }}:27017 --ssl --sslAllowInvalidCertificates /data/bin/mongo_replica_set.js
    - runas: {{ user }}

pod_boot_mongo_replica_set_wait2:
  cmd.run:
    - name: echo '.'; sleep 5; echo '.'; sleep 5; echo '.'; sleep 5

pod_boot_mongo_replica_set_run2:
  cmd.run:
    - name: {{ mongo_exe }} {{ hostname }}.{{ domain }}:27017 --ssl --sslAllowInvalidCertificates /data/bin/mongo_replica_set.js
    - runas: {{ user }}

{% endif %} #}

