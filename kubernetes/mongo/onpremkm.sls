{#
 # Description
 #  - this state updates the on-prem keymanager url
-#}
{% from 'common/env_vars.sls' import hostname,domain,user,group,stype %}

{% set mongo_exe = '/opt/mongo/bin/mongo' %}

{% set km_external = salt['grains.get']('km_external', 'off') %}

{% set mongo_list = salt['grains.get']('mongos', '') %}
{% set mongo_separator = domain + ':27017,' %}
{% set mongo_servers = mongo_list|join(mongo_separator) + domain + ':27017' %}

{% if (stype == 'mongo' or 'mongo' in stype) and km_external != 'off' %} #{

mongo_create_km_update_dir:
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

mongo_create_km_update_bin:
  file.managed:
    - name: /data/bin/updateOnPremKM.js
    - source: salt://mongo/files/updateOnPremKM.js
    - mode: 644
    - user: {{ user }}
    - group: {{ group }}

replace_km_url:
  file.replace:
    - name: /data/bin/updateOnPremKM.js
    - pattern: KM_URL
    - repl: https://{{ km_external }}/relay
    - backup: False
    - show_changes: False

replace_km_url_run:
  cmd.run:
    - shell: /bin/bash
    - name: {{ mongo_exe }} {{ mongo_servers }}/maestro --ssl --sslAllowInvalidCertificates /data/bin/updateOnPremKM.js
    - user: {{ user }}
    - failhard: True

{% endif %} #}
