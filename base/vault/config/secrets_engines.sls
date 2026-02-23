{% set token = salt['pillar.get']('vault_config:auth:token',
               salt['pillar.get']('vault:tokens:admin', None) ) %}
{% set certificates = salt['pillar.get']('vault:secrets_engines:certificates', None) %}
{% set secrets = salt['pillar.get']('vault:secrets_engines:secrets', None) %}
{% set configs = salt['pillar.get']('vault:secrets_engines:configs', None) %}

{% if token %}

vault_secrets_engine_certificates:
  vault_components.enable_secrets_engine:
    - backend_path: {{ certificates['name'] }}
    - backend_component: {{ certificates['type'] }}
    - description: Stores certificates in KV.
    - vault_config:
        auth:
          token: {{ token }}

vault_secrets_engine_secrets:
  vault_components.enable_secrets_engine:
    - backend_path: {{ secrets['name'] }}
    - backend_component: {{ secrets['type'] }}
    - description: Stores secrets in KV.
    - vault_config:
        auth:
          token: {{ token }}

vault_secrets_engine_configs:
  vault_components.enable_secrets_engine:
    - backend_path: {{ configs['name'] }}
    - backend_component: {{ configs['type'] }}
    - description: Stores configs in KV.
    - vault_config:
        auth:
          token: {{ token }}

{% endif %}
