{% from 'common/env_vars.sls' import env,repo_base_url %}

{% set user = 'root' %}
{% set group = 'root' %}
{% set version = salt['pillar.get']('vault:version', "1.3.4" ) %}
{% set md5 = salt['pillar.get']('vault:md5', "e33db8ddce2c64bc917c48f3f937dc5e" ) %}

vault_perms:
  file.directory:
    - name: /opt/vault
    - user: {{ user }}
    - group: {{ group }}
    - dir_mode: 755
    - makedirs: True

vault_bin_dir:
  file.directory:
    - name: /opt/vault/bin
    - user: {{ user }}
    - group: {{ group }}
    - dir_mode: 755
    - makedirs: True

vault_conf_dir:
  file.directory:
    - name: /opt/vault/config
    - user: {{ user }}
    - group: {{ group }}
    - dir_mode: 755
    - makedirs: True

vault_unzip:
  archive.extracted:
    - name: /opt/vault/bin
    - source: {{ repo_base_url }}/artifactory/simple/services/vault/vault/{{ version }}/vault_{{ version }}_linux_amd64.zip
    - source_hash: md5={{ md5 }}
    - enforce_toplevel: False
    - archive_format: zip
    - onlyif: test "$(vault --version | cut -d 'v' -f 2)" != "{{ version }}"

vault_symlink:
  file.symlink:
    - name: /usr/local/bin/vault
    - target: /opt/vault/bin/vault
