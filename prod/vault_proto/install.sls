{% from 'common/env_vars.sls' import env,repo_base_url %}

{% set user = 'root' %}
{% set group = 'root' %}

vault_bin_dir:
  file.directory:
    - name: /opt/vault/bin
    - user: {{ user }}
    - group: {{ group }}
    - mode: 775
    - makedirs: True

vault_conf_dir:
  file.directory:
    - name: /data/vault/conf
    - user: {{ user }}
    - group: {{ group }}
    - mode: 755
    - makedirs: True

vault_policies_dir:
  file.directory:
    - name: /data/vault/policies
    - user: {{ user }}
    - group: {{ group }}
    - mode: 755
    - makedirs: True

vault_unzip:
  archive.extracted:
    - name: /opt/vault/bin
    - source: {{ repo_base_url }}/artifactory/simple/services/vault/vault/0.5.2/vault_0.5.2_linux_amd64.zip
    - source_hash: md5=7d0f546d19c8e7e1eb5f8856bfa4cc29
    - archive_format: zip
    - if_missing: /opt/vault/bin/vault

vault_perms:
  file.directory:
    - name: /opt/vault
    - user: {{ user }}
    - group: {{ group }}
    - dir_mode: 755
    - recurse:
        - user
        - group
        - mode

vault_policies_utility:
  file.managed:
    - name: /opt/vault/bin/policies.sh
    - source: salt://vault/files/policies.sh
    - user: {{ user }}
    - group: {{ user }}
    - mode: 755

vault_policies_pods_list:
  file.managed:
    - name: /opt/vault/bin/policies_pods_list.txt
    - source: salt://vault/files/policies_pods_list.txt
    - user: {{ user }}
    - group: {{ user }}
    - mode: 755

