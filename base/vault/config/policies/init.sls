# look for token in vault_config inline pillar, then look in vault.sls pillar file
{% set token = salt['pillar.get']('vault_config:auth:token',
               salt['pillar.get']('vault:tokens:admin', None) ) %}
{% set salt_envs = salt['pillar.get']('vault:policies:salt-master:envs', []) %}
{% set certs_store_name = salt['pillar.get']('vault:secrets_engines:certificates:name', None) %}
{% set secrets_store_name = salt['pillar.get']('vault:secrets_engines:secrets:name', None) %}
{% set configs_store_name = salt['pillar.get']('vault:secrets_engines:configs:name', None) %}

{% if token %}

{% for salt_env in salt_envs %}
vault_policy_salt_master_{{ salt_env }}:
  vault_policies.load:
    - name: salt-master-{{ salt_env }}
    - source: salt://vault/config/policies/files/salt-master.hcl
    - template: jinja
    - defaults:
{% if salt_env == "prod" %}
        salt_envs: {{ salt_envs }}
{% else %}
        salt_envs: [{{ salt_env }}]
{% endif %}
        certs_store_name: {{ certs_store_name }}
        secrets_store_name: {{ secrets_store_name }}
        configs_store_name: {{ configs_store_name }}
    - vault_config:
        auth:
          token: {{ token }}
{% endfor %}

vault_policy_pod_instance:
  vault_policies.load:
    - name: pod-instance
    - source: salt://vault/config/policies/files/pod-instance.hcl
    - template: jinja
    - defaults:
        certs_store_name: {{ certs_store_name }}
        secrets_store_name: {{ secrets_store_name }}
        configs_store_name: {{ configs_store_name }}
    - vault_config:
        auth:
          token: {{ token }}

{% endif %}
