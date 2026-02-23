{% from 'common/env_vars.sls' import stype %}
{% from 'infra/security/assets/inc.sls' import security_apps_dir %}

{% set user = pillar['mongo']['user'] %}
{% set group = pillar['mongo']['group'] %}

{% if stype == 'mongo' or 'mongo' in stype %}

mongo_install_certs:
  file.recurse:
    - name: /data/mongo/certs
    - source: salt://_a_binaries/certs/{{ security_apps_dir }}/mongo
    - include_empty: True
    - user: {{ user }}
    - group: {{ group }}
    - show_diff: False

{% endif %}

