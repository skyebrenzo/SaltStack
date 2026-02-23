# ===========================================================================================
# Purpose:
# clear all data in mongo
# ===========================================================================================
{% from 'common/env_vars.sls' import pod_name,user,group,pod_defaults,hostname,domain, stype %}

{% if stype == 'mongo' or 'mongo' in stype %}

{% set mongo_exe = '/opt/mongo/bin/mongo' %}

{% set user = 'mongod' %}
{% set group = 'mongod' %}

mongo_data_wipe:
  cmd.run:
    - name: {{ mongo_exe }} maestro --ssl --sslAllowInvalidCertificates --eval "db.getCollectionNames().forEach(function(c) { if (c.indexOf(\"system.\") == -1) db[c].drop(); });"
#    - name: {{ mongo_exe }} maestro --ssl --sslAllowInvalidCertificates --eval "db.getCollection('connectors').count()"
    - runas: {{ user }}
    - onlyif: |
        [ "{{ hostname }}.{{ domain }}:27017" == $({{ mongo_exe }} $(hostname):27017/maestro --ssl --sslAllowInvalidCertificates  --quiet --eval "db.isMaster().primary") ] ||
        [ "{{ hostname }}:27017" == $({{ mongo_exe }} $(hostname):27017/maestro --ssl --sslAllowInvalidCertificates --quiet --eval "db.isMaster().primary") ]

{% endif %}
