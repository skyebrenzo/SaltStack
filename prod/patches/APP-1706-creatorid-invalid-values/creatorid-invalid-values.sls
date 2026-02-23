{#
 #
 # Description
 #  - this state updates the apprepository mongo collection
 #  - this state is critical and we "failhard" if there is any error
 #  - this is because any related states would likely not work without collections
-#}
{% from 'common/env_vars.sls' import hostname,domain,stype %}

{% set mongo_exe = '/opt/mongo/bin/mongo' %}
{% set user = 'mongod' %}
{% set group = 'mongod' %}

{% set mongo_boot = salt['grains.get']('mongo_boot', 'off') %}

{# safe to run on all mongo instances since we check which one is the master in the onlyif clause #}
{% if stype == 'mongo' or 'mongo' in stype %} #{

creatorid_invalid_values_script:
  file.managed:
    - name: /data/bin/APP-1706-remove-invalid-creatorId.js
    - source: salt://patches/APP-1706-creatorid-invalid-values/files/APP-1706-remove-invalid-creatorId.js
    - mode: 644
    - user: {{ user }}
    - group: {{ group }}



creatorid_invalid_values_run:
  cmd.run:
    - shell: /bin/bash
    - name: {{ mongo_exe }} localhost:27017/maestro --ssl --sslAllowInvalidCertificates /data/bin/APP-1706-remove-invalid-creatorId.js
    - runas: {{ user }}
    - failhard: True
    - onlyif: |
        [ "{{ hostname }}.{{ domain }}:27017" == $({{ mongo_exe }} localhost:27017/maestro --ssl --sslAllowInvalidCertificates --quiet --eval "db.isMaster().primary") ] ||
        [ "{{ hostname }}:27017" == $({{ mongo_exe }} localhost:27017/maestro --ssl --sslAllowInvalidCertificates --quiet --eval "db.isMaster().primary") ]
{% endif %} #}
