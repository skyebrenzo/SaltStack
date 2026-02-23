{% from 'orch/jwk/inc.sls' import jwk_script, generator_bin, pillar_default_file  %}
# Generate a key pair 
pod_generate_keypair_jwk:
  cmd.run:
    - name: bash {{ jwk_script }} -e {{ saltenv }} -g {{ generator_bin }} --action=key-generate -j NO_JIRA
    - runas: root