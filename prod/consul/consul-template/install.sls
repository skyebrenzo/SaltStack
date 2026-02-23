{% from 'common/env_vars.sls' import env,repo_base_url %}

{% set user = 'consul' %}
{% set group = 'consul' %}

consul_template_dir:
  file.directory:
    - name: /opt/consul/bin
    - user: {{ user }}
    - group: {{ group }}
    - mode: 750
    - makedirs: True

consul_template_conf_dir:
  file.directory:
    - name: /data/consul-template/conf
    - user: {{ user }}
    - group: {{ group }}
    - mode: 750
    - makedirs: True

consul_template_unzip:
  archive.extracted:
    - name: /opt/consul/bin
    - source: {{ repo_base_url }}/artifactory/simple/services/consul-template/consul-template/0.15.0/consul-template_0.15.0_linux_amd64.zip
    - source_hash: md5=2512f110494509cb912f93b778051a2d
    - archive_format: zip
    - if_missing: /opt/consul/bin/consul-template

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

