{#
 # Description
 #  - this state creates the mongo collections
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


plat_adduri_quickws_script:
  file.managed:
    - name: /data/bin/add-quickws-uri.js
    - source: salt://patches/PLAT-4495-quickws/files/add-quickws-uri.js
    - mode: 644
    - user: {{ user }}
    - group: {{ group }}



plat_adduri_quickws_run:
  cmd.run:
    - shell: /bin/bash
    - name: {{ mongo_exe }} localhost:27017/maestro --ssl --sslAllowInvalidCertificates /data/bin/add-quickws-uri.js
    - runas: {{ user }}
    - failhard: True
    - onlyif: |
        [ "{{ hostname }}.{{ domain }}:27017" == $({{ mongo_exe }} localhost:27017/maestro --ssl --sslAllowInvalidCertificates --quiet --eval "db.isMaster().primary") ] ||
        [ "{{ hostname }}:27017" == $({{ mongo_exe }} localhost:27017/maestro --ssl --sslAllowInvalidCertificates --quiet --eval "db.isMaster().primary") ]

{% endif %} #}
