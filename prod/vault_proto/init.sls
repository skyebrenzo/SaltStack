{% from 'common/env_vars.sls' import stype %}

{% if stype == 'vault' or 'vault' in stype %}

include:
  - vault_proto.install
  - vault_proto.config
  - vault_proto.start

{% endif %}

