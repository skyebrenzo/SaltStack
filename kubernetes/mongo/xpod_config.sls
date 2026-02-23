{% from 'common/env_vars.sls' import hostname,domain,user,group,stype,pod_eid,public_pod %}

{% set mongo_exe = '/opt/mongo/bin/mongo' %}

{% set mongo_list = salt['grains.get']('mongos', '') %}
{% set mongo_separator = domain + ':27017,' %}
{% set mongo_servers = mongo_list|join(mongo_separator) + domain + ':27017' %}

{% if stype == 'mongo' or 'mongo' in stype %} #{

mongo_xpod_config_script_prerequisite:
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

mongo_xpod_config_script_init:
  file.managed:
    - name: /data/bin/xpod_config.js
    - source: salt://mongo/files/xpod_config.js
    - mode: 644
    - user: {{ user }}
    - group: {{ group }}

mongo_xpod_config_script_replace_external_pod_id:
  file.replace:
    - name: /data/bin/xpod_config.js
    - pattern: <REPLACE_ME_POD_ID_EXTERNAL>
    - repl: '{{ pod_eid }}'

mongo_xpod_config_script_replace_public_pod:
  file.replace:
    - name: /data/bin/xpod_config.js
    - pattern: <REPLACE_ME_PUBLIC_POD>
    - repl: '{{ public_pod|lower }}'

mongo_xpod_config_script_exec:
  cmd.run:
    - shell: /bin/bash
    - name: {{ mongo_exe }} {{ mongo_servers }}/maestro --ssl --sslAllowInvalidCertificates /data/bin/xpod_config.js
    - user: {{ user }}
    - failhard: True

{% endif %} #}
