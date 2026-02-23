{#
 # Description
 #  - this state creates the mongo collections
 #  - this state is critical and we "failhard" if there is any error
 #  - this is because any related states would likely not work without collections
-#}
{% from 'common/env_vars.sls' import hostname,domain,user,group,stype %}

{% set mongo_exe = '/opt/mongo/bin/mongo' %}

{% set mongo_boot = salt['grains.get']('mongo_boot', 'off') %}

{% set mongo_list = salt['grains.get']('mongos', '') %}
{% set mongo_separator = domain + ':27017,' %}
{% set mongo_servers = mongo_list|join(mongo_separator) + domain + ':27017' %}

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


mongo_create_collections_run:
  cmd.run:
    - shell: /bin/bash
    - name: {{ mongo_exe }} {{ mongo_servers }}/maestro --ssl --sslAllowInvalidCertificates /data/bin/createCollections.js
    - user: {{ user }}
    - failhard: True

{% endif %} #}
