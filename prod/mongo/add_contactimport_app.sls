{#
 # Description
 #  - this state add Contact Import app
-#}
{% from 'common/env_vars.sls' import hostname,domain,stype %}

{% set mongo_exe = '/opt/mongo/bin/mongo' %}
{% set user = 'mongod' %}
{% set group = 'mongod' %}

{# safe to run on all mongo instances since we check which one is the master in the onlyif clause #}
{% if stype == 'mongo' or 'mongo' in stype %} #{

mongo_add_contactimport_app_bin:
  file.managed:
    - name: /data/bin/app_add_contactimport.js
    - source: salt://mongo/files/app_add_contactimport.js
    - mode: 644
    - makedirs: True
    - user: {{ user }}
    - group: {{ group }}

mongo_add_contactimport_test1:
  cmd.run:
    - name: echo {{ grains['localhost'] }}:27017

mongo_add_contactimport_test2:
  cmd.run:
    - name: echo {{ hostname }}.{{ domain }}:27017

mongo_add_contactimport_test3:
  cmd.run:
    - name: echo $({{ mongo_exe }} $(hostname):27017/maestro --ssl --sslAllowInvalidCertificates --quiet --eval "db.isMaster().primary")

mongo_add_contactimport_app_run:
  cmd.run:
    - shell: /bin/bash
    - name: {{ mongo_exe }} $(hostname):27017/maestro --ssl --sslAllowInvalidCertificates /data/bin/app_add_contactimport.js
    - runas: {{ user }}
    - failhard: True
    - onlyif: |
        [ "{{ hostname }}.{{ domain }}:27017" == $({{ mongo_exe }} $(hostname):27017/maestro --ssl --sslAllowInvalidCertificates --quiet --eval "db.isMaster().primary") ] ||
        [ "{{ hostname }}:27017" == $({{ mongo_exe }} $(hostname):27017/maestro --ssl --sslAllowInvalidCertificates --quiet --eval "db.isMaster().primary") ]
{% endif %} #}
