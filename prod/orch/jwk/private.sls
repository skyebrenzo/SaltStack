{% from 'orch/jwk/inc.sls' import pillar_default_file,vault_secret_base_path %}
{% set envJwtSigningKey = salt['secrets.get']( vault_secret_base_path + '/current/envJwtSigningKey',output='json') %}


default_pillar_backup:
  file.copy:
    - name: {{ pillar_default_file + '.pre_common-jwt' }}
    - source: {{ pillar_default_file }}
    - force: True
    - user: root
    - group: root
    - mode: 600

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
            envJwtSigningKey:
              content: '{{ envJwtSigningKey | base64_encode }}'
    - reload_pillar: True
