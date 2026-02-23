# State to change the rs name of the pod.
{% from 'common/env_vars.sls' import hostname,domain %}

{% set mongo_exe = '/opt/mongo/bin/mongo' %}
{% set user = 'mongod' %}
{% set group = 'mongod' %}

{% set podname = hostname + '.' + domain %}

# State to copy the files to the location
ce_mongo_replica_set_js:
  file.managed:
    - name: /tmp/mongo_replica_set_change.js
    - source: salt://cloud-endurance/files/mongo_rs.jinja
    - user: {{ user }}
    - group: {{ group }}
    - mode: 755
    - template: jinja
    - defaults:
        podname: {{ podname }}


ce_mongo_replica_set_wait1:
  cmd.run:
    - name: echo '.'; sleep 5; echo '.'; sleep 5; echo '.'; sleep 5

ce_mongo_replica_set_run1:
  cmd.run:
    - name: {{ mongo_exe }} {{ hostname }}.{{ domain }}:27017 --ssl --sslAllowInvalidCertificates /tmp/mongo_replica_set_change.js
    - runas: {{ user }}
