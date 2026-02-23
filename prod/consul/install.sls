{% from 'common/env_vars.sls' import env,repo_base_url %}

{% set user = 'consul' %}
{% set group = 'consul' %}

{% set cert = 'sym_infra_' + env + '_wildcard4' %}

consul_dir:
  file.directory:
    - name: /opt/consul/bin
    - user: {{ user }}
    - group: {{ group }}
    - mode: 750
    - makedirs: True

consul_conf_dir:
  file.directory:
    - name: /data/consul/conf
    - user: {{ user }}
    - group: {{ group }}
    - mode: 750
    - makedirs: True

consul_unzip:
  archive.extracted:
    - name: /opt/consul/bin
    - source: {{ repo_base_url }}/artifactory/simple/services/consul/consul/0.9.3/consul_0.9.3_linux_amd64.zip
    - source_hash: md5=680cee1f3b28581772141b586cd5ffcd
    - archive_format: zip
    - enforce_toplevel: False
    - if_missing: /opt/consul/bin/consul

consul_certs_dir:
  file.directory:
    - name: /opt/consul/certs
    - user: {{ user }}
    - group: {{ group }}
    - mode: 750
    - makedirs: True

consul_cert_key:
  file.managed:
    - name: /opt/consul/certs/{{ cert }}.key
    - source: salt://_a_binaries/certs/{{ cert }}/{{ cert }}.key
    - user: {{ user }}
    - group: {{ group }}
    - mode: 640

consul_cert_pem:
  file.managed:
    - name: /opt/consul/certs/{{ cert }}.pem
    - source: salt://_a_binaries/certs/{{ cert }}/{{ cert }}.pem
    - user: {{ user }}
    - group: {{ group }}
    - mode: 640

consul_cert_pem_full_chain:
  file.managed:
    - name: /opt/consul/certs/{{ cert }}_full.pem
    - source: salt://_a_binaries/certs/{{ cert }}/{{ cert }}_full.pem
    - user: {{ user }}
    - group: {{ group }}
    - mode: 640

consul_perms:
  file.directory:
    - name: /opt/consul
    - user: {{ user }}
    - group: {{ group }}
    - dir_mode: 750
    - recurse:
        - user
        - group
        - mode

