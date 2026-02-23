{% for salt_env in salt_envs %}
path "{{ certs_store_name }}/data/{{ salt_env }}/*" {
  capabilities = [ "create", "update", "read", "delete", "list" ]
}

path "{{ certs_store_name }}/metadata/{{ salt_env }}/*" {
  capabilities = [ "read", "list" ]
}

path "{{ certs_store_name }}/data/by_san/*" {
  capabilities = [ "create", "update", "read", "delete", "list" ]
}

path "{{ certs_store_name }}/metadata/by_san/*" {
  capabilities = [ "read", "list" ]
}

path "{{ secrets_store_name }}/data/{{ salt_env }}/*" {
  capabilities = [ "create", "update", "read", "delete", "list" ]
}

path "{{ secrets_store_name }}/metadata/{{ salt_env }}/*" {
  capabilities = [ "read", "list" ]
}

path "{{ configs_store_name }}/data/{{ salt_env }}/*" {
  capabilities = [ "create", "update", "read", "delete", "list" ]
}

path "{{ configs_store_name }}/metadata/{{ salt_env }}/*" {
  capabilities = [ "read", "list" ]
}

{% endfor %}

path "sys/auth" {
  capabilities = ["read"]
}

path "auth/userpass/users" {
  capabilities = ["create", "update"]
}

path "auth/userpass/users/*" {
  capabilities = ["read", "create", "update"]
}

path "identity/entity" {
  capabilities = ["create", "update"]
}

path "identity/entity/id/*" {
  capabilities = ["update"]
}

path "identity/entity/name/*" {
  capabilities = ["read"]
}

path "identity/entity-alias" {
  capabilities = ["create", "update"]
}

path "identity/entity-alias/id/*" {
  capabilities = ["read", "update"]
}
