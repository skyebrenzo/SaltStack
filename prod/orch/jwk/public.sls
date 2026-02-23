{#% from 'common/env_vars.sls' import pod_defaults, pod_config %#}
{% from 'orch/jwk/inc.sls' import pillar_default_file, vault_secret_base_path, consul_token, consul_server %}
{% set envJwtPublicKeySet = salt['secrets.get']( vault_secret_base_path + '/current/envJwtPublicKeySetIds',output='json') %}

# Consul: write public jwk set
{% set base_path = saltenv %}
{% set consul_map = { '/defaults/idm/envJwtPublicKeySet': envJwtPublicKeySet } %}
{% for x,y in consul_map.items() %}
consul_store_{{ loop.index}}:
  module.run:
    - name: consul.put
    - consul_url: "{{ consul_server }}"
    - token: {{ consul_token }}
# we do not encode json value here on purpose, because developers do not support dquoted json strings
    - value: {{y}}
    - key: "{{ base_path }}/{{ x }}"
{% endfor %}

default_pillar_backup:
  file.copy:
    - name: {{ pillar_default_file + '.pre_jwks' }}
    - source: {{ pillar_default_file }}
    - force: True
    - user: root
    - group: root
    - mode: 600

# Pillar: write public jwk set to pod pillar so we can update ZK config
# https://pyyaml.org/wiki/PyYAMLDocumentation  no way to ignore case while sorting, sorry
pod_default_jwt_update:
  file.serialize:
    - name: {{ pillar_default_file }}
    - formatter: yaml
    - merge_if_exists: True
    - create: False
    - backup: minion
    - serializer_opts:
      - explicit_start: True
      - default_flow_style: False
      - indent: 2
    - dataset:
        pod_defaults:
          idm:
            envJwtPublicKeySet:
              content: '{{ envJwtPublicKeySet | base64_encode }}'
    - reload_pillar: True
