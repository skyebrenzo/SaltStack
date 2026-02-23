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

mongo_create_collections_dir:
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

mongo_create_collections_bin:
  file.managed:
    - name: /data/bin/createCollections.js
    - source: salt://mongo/files/createCollections.js
    - mode: 644
    - user: {{ user }}
    - group: {{ group }}

mongo_create_collections_test1:
  cmd.run:
    - name: echo {{ grains['localhost'] }}:27017

mongo_create_collections_test2:
  cmd.run:
    - name: echo {{ hostname }}.{{ domain }}:27017

mongo_create_collections_test3:
  cmd.run:
    - name: echo $({{ mongo_exe }} $(hostname):27017/maestro --ssl --sslAllowInvalidCertificates --quiet --eval "db.isMaster().primary")

mongo_create_collections_run:
  cmd.run:
    - shell: /bin/bash
    - name: {{ mongo_exe }} $(hostname):27017/maestro --ssl --sslAllowInvalidCertificates /data/bin/createCollections.js
    - runas: {{ user }}
    - failhard: True
    - onlyif: |
        [ "{{ hostname }}.{{ domain }}:27017" == $({{ mongo_exe }} $(hostname):27017/maestro --ssl --sslAllowInvalidCertificates --quiet --eval "db.isMaster().primary") ] ||
        [ "{{ hostname }}:27017" == $({{ mongo_exe }} $(hostname):27017/maestro --ssl --sslAllowInvalidCertificates --quiet --eval "db.isMaster().primary") ]

{% endif %} #}
