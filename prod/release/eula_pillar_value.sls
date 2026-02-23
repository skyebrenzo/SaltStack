{% from 'common/env_vars.sls' import pod_config %}

{% set eula = salt['pillar.get'](pod_config + ':eula', 'EULA not defined') %}

eula_pillar_value_cmd1:
  cmd.run:
    - name: echo "pod_config {{ pod_config }}. eula {{ eula }}."
