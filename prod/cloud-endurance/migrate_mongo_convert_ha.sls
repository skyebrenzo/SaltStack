# State to change the rs name of the pod.
{% from 'common/env_vars.sls' import env,stype,os,hostname,domain,allinone with context %}

{% set salt_major_ver = salt['grains.get']('saltversioninfo')[0] %}

{% set pod = salt['grains.get']('pod', '') %}
{% set mongo_boot = salt['grains.get']('mongo_boot', False) %}
{% set mongo_replicas_list = salt['grains.get']('mongo_replicas') %}
{% if not mongo_replicas_list %}
{% set mongo_replicas_list = [hostname + '.' + domain] %}
{% endif %}

{% set mongo_exe = '/opt/mongo/bin/mongo' %}
{% set user = 'mongod' %}
{% set group = 'mongod' %}

{% if mongo_boot == True %}
# State to copy the files to the location
# If salt minion version running larger then 2018.3.3, then append "| tojson" to mongo_replica_list template
# It can't be added ahead since jinja will validate all before version evalidate.
ce_mongo_convert_ha_js:
  file.managed:
    - name: /tmp/mongo_convert_ha.js
    - source: salt://cloud-endurance/files/mongo_convert_ha.jinja
    - user: {{ user }}
    - group: {{ group }}
    - mode: 755
    - template: jinja
    - defaults:
        mongo_replicas_list: {{ mongo_replicas_list|tojson }}
        domain: {{ domain }}

ce_mongo_convert_ha_wait1:
  cmd.run:
    - name: echo '.'; sleep 5; echo '.'; sleep 5; echo '.'; sleep 5

ce_mongo_convert_ha_run1:
  cmd.run:
    - name: {{ mongo_exe }} {{ hostname }}.{{ domain }}:27017 --ssl --sslAllowInvalidCertificates /tmp/mongo_convert_ha.js
    - runas: {{ user }}

{% endif %}

