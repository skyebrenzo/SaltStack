{% from 'common/env_vars.sls' import stype,public_pod,hostname %}
{% from 'mongodb_atlas/config.sls' import mongo_org_shell_version %}

stype:
  grains.list_absent:
    - value: mongodb_atlas_client

sroles:
  grains.list_absent:
    - value: mongodb_atlas_client

mongo_client_uninstall:
  pkg.removed:
    - name: mongodb-org-shell
    - version: {{ mongo_org_shell_version }}

{# If mionion is sftp and not public (see: sftp/init.sls) mongo need to stay installed #}
{% if ( stype == 'sftp' or 'sftp' in stype ) and not public_pod %}
include:
  - mongo.install
{% endif %}
