{# script to sync data directory and git -#}
{% from 'common/env_vars.sls' import stype -%}
{% if stype == 'salt-master' or 'salt-master' in stype %}

include:
  - .setup.init_git

{% endif -%}