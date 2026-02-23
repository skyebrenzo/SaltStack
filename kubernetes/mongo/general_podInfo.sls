{% from 'common/env_vars.sls' import hostname,domain,user,group,stype,pod_eid,public_pod %}

{% set mongo_exe = '/opt/mongo/bin/mongo' %}

{% set mongo_list = salt['grains.get']('mongos', '') %}
{% set mongo_separator = domain + ':27017,' %}
{% set mongo_servers = mongo_list|join(mongo_separator) + domain + ':27017' %}

{% if stype == 'mongo' or 'mongo' in stype %} #{

general_podInfo_script_prerequisite:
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

general_podInfo_script_init:
  file.managed:
    - name: /data/bin/general_podInfo.js
    - source: salt://mongo/files/general_podInfo.js
    - mode: 644
    - user: {{ user }}
    - group: {{ group }}

general_podInfo_script_exec:
  cmd.run:
    - shell: /bin/bash
    - name: {{ mongo_exe }} {{ mongo_servers }}/maestro --ssl --sslAllowInvalidCertificates /data/bin/general_podInfo.js
    - user: {{ user }}
    - failhard: True

{% endif %} #}
