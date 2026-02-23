{% from 'common/env_vars.sls' import hostname,domain,user,group,stype,is_df2_enabled %}

{% set mongo_exe = '/opt/mongo/bin/mongo' %}

{% set mongo_list = salt['grains.get']('mongos', '') %}
{% set mongo_separator = domain + ':27017,' %}
{% set mongo_servers = mongo_list|join(mongo_separator) + domain + ':27017' %}

{% if (stype == 'mongo' or 'mongo' in stype) and is_df2_enabled == true %} #{

preapply:
  cmd.run:
    - name: echo DF2 - Applying EMF and DF2 configurations to Mongo

mongo_df2_config_script_prerequisite:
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

mongo_df2_config_script_init:
  file.managed:
    - name: /data/bin/df2_config.js
    - source: salt://mongo/files/df2_config.js
    - mode: 644
    - user: {{ user }}
    - group: {{ group }}

mongo_df2_config_script_exec:
  cmd.run:
    - shell: /bin/bash
    - name: {{ mongo_exe }} {{ mongo_servers }}/maestro --ssl --sslAllowInvalidCertificates /data/bin/df2_config.js
    - user: {{ user }}
    - failhard: True

{% endif %} #}
