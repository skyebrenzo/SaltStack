{% from 'common/env_vars.sls' import stype_list %}

{% if 'salt-master' in stype_list %}

include:
  - vault.install

{% endif %}
