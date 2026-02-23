{% from 'common/env_vars.sls' import env,pod_name,sroles %}

{% if ( env in ['dev', 'qa'] ) or ( 'salt-master' in sroles ) %}

{% if sroles == 'salt-master' or 'salt-master' in sroles %}

include:
  - common.users.salt_master

{% else %}

include:
  - common.users.salt_minion

{% endif %}

{% else %}

common_users_noop:
  cmd.run:
    - name: echo "common users:"" create users not enabled for this instance..."

{% endif %}

