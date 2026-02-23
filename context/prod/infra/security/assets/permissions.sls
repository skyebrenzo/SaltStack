## =====================================================================
#
#   State to make sure the permission for the file are correct
#
## =====================================================================
{% from 'common/env_vars.sls' import sroles %}

{% if sroles == 'salt-master' or 'salt-master' in sroles %}


# ==========================================================
# Manage the assets directory
# ==========================================================
{% for dir in ['assets','assets-public'] %}

infra_security_assets_permissions_{{ dir | replace(".","_") }}:
  file.directory:
    - name: /data/salt/_a_binaries/certs/{{ dir }}
    - user: root
    - group: devops
    - recurse:
      - user
      - group

{% endfor %}

{% endif %}
