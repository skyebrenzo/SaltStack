{% set token = salt['pillar.get']('vault_config:auth:token',
               salt['pillar.get']('vault:tokens:admin', None) ) %}

{% if token %}

vault_auth_userpass:
  vault_components.enable_auth_method:
    - backend_path: userpass
    - backend_component: userpass
    - description: userpass engine for pod-instance authentication.
    - vault_config:
        auth:
          token: {{ token }}

{% endif %}