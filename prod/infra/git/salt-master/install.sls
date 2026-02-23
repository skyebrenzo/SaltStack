{# script to sync data directory and git -#}
{% from 'common/env_vars.sls' import stype -%}
{% if stype == 'salt-master' or 'salt-master' in stype %}

{% from 'infra/git/common/inc.sls' import user,group -%}
include:
  - .install.git_ssh_key
  - .install.sync_script

{% endif -%}

