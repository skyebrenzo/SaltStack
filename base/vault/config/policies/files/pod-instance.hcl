path "{{ certs_store_name }}/data/{% raw %}{{ identity.entity.metadata.env }}/pods/{{ identity.entity.metadata.pod_name }}{% endraw %}/*" {
  capabilities = [ "read", "list" ]
}

path "{{ certs_store_name }}/metadata/{% raw %}{{ identity.entity.metadata.env }}/pods/{{ identity.entity.metadata.pod_name }}{% endraw %}/*" {
  capabilities = [ "read", "list" ]
}

path "{{ certs_store_name }}/data/{% raw %}{{ identity.entity.metadata.env }}{% endraw %}/pods-common/*" {
  capabilities = [ "read", "list" ]
}

path "{{ certs_store_name }}/metadata/{% raw %}{{ identity.entity.metadata.env }}{% endraw %}/pods-common/*" {
  capabilities = [ "read", "list" ]
}

path "{{ secrets_store_name }}/data/{% raw %}{{ identity.entity.metadata.env }}/pods/{{ identity.entity.metadata.pod_name }}{% endraw %}/*" {
  capabilities = [ "read", "list" ]
}

path "{{ secrets_store_name }}/metadata/{% raw %}{{ identity.entity.metadata.env }}/pods/{{ identity.entity.metadata.pod_name }}{% endraw %}/*" {
  capabilities = [ "read", "list" ]
}

path "{{ secrets_store_name }}/data/{% raw %}{{ identity.entity.metadata.env }}{% endraw %}/pods-common/*" {
  capabilities = [ "read", "list" ]
}

path "{{ secrets_store_name }}/metadata/{% raw %}{{ identity.entity.metadata.env }}{% endraw %}/pods-common/*" {
  capabilities = [ "read", "list" ]
}

path "{{ configs_store_name }}/data/{% raw %}{{ identity.entity.metadata.env }}/pods/{{ identity.entity.metadata.pod_name }}{% endraw %}/*" {
  capabilities = [ "read", "list" ]
}

path "{{ configs_store_name }}/metadata/{% raw %}{{ identity.entity.metadata.env }}/pods/{{ identity.entity.metadata.pod_name }}{% endraw %}/*" {
  capabilities = [ "read", "list" ]
}

path "{{ configs_store_name }}/data/{% raw %}{{ identity.entity.metadata.env }}{% endraw %}/pods-common/*" {
  capabilities = [ "read", "list" ]
}

path "{{ configs_store_name }}/metadata/{% raw %}{{ identity.entity.metadata.env }}{% endraw %}/pods-common/*" {
  capabilities = [ "read", "list" ]
}
