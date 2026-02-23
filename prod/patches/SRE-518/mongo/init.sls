{% from 'common/env_vars.sls'                           import default_user,default_group,stype,pod_config,pod_defaults %}
{% from 'infra/security/assets/inc.sls'                 import security_apps_dir %}

{% set user = pillar['mongo']['user'] %}
{% set group = pillar['mongo']['group'] %}

{% if stype == 'mongo' or 'mongo' in stype %}

# ==========================================================
# Certs & Keystores
# ==========================================================
include:
  - infra.security.assets.inc

## ==========================================================
## Certs
## ==========================================================
mongo_install_certs:
  file.recurse:
    - name: /data/mongo/certs
    - source: salt://_a_binaries/certs/{{ security_apps_dir }}/mongo
    - include_empty: True
    - user: {{ user }}
    - group: {{ group }}
    - show_diff: False

{% endif %}

