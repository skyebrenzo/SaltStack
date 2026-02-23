{% from 'common/env_vars.sls' import env %}

wenger_uninstall:
  pkg.removed:
    - name: symphony-wenger
    - fromrepo: symphony_sbe_{{ env }}

