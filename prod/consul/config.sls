{% from 'common/env_vars.sls' import env,hostname,short_region,
                                     stype,pod_config,pod_defaults,domain %}

{% set user = 'consul' %}
{% set group = 'consul' %}

{% set datacenter = short_region %}
{% if datacenter == 'None' %}
  {% set datacenter = 'ause1' %}
{% endif %}
{% set node_name = hostname %}
{% set data_dir = '/data/consul/data' %}
{% set web_dir = '/data/consul/web' %}
{% set certs_dir = '/opt/consul/certs' %}
{% set log_level = 'WARN' %}

{% set consul_key = salt['pillar.get'](pod_defaults + ':consul_key') %}
{% set client_token = salt['pillar.get'](pod_config + ':client_token') %}

{% if stype == 'consul' or 'consul' in stype %}
{% set config_name = 'client' %}
{% set client_ip = '127.0.0.1' %}
{% set bind_ip = salt['grains.get']('ipv4')[0] %}
{% elif stype == 'consul-server' or 'consul-server' in stype %}
{% set config_name = 'server' %}
{% set client_ip = salt['grains.get']('ipv4')[0] %}
{% set bind_ip = salt['grains.get']('ipv4')[0] %}
{% endif %}

{% set consul_server = "sym-infra-" + env + "-consul" + '.' + domain %}
{% set cert = 'sym_infra_' + env + '_wildcard4' %}
{% set ca_file = '/etc/pki/ca-trust/extracted/pem/tls-ca-bundle.pem' %}

consul_bash:
  file.append:
    - name: /home/consul/.bash_profile
    - text: |
        export PATH=$PATH:/opt/consul/bin

consul_config:
  file.managed:
    - name: /data/consul/conf/{{ config_name }}.json
    - source: salt://consul/files/conf_{{ config_name }}.jinja
    - user: {{ user }}
    - group: {{ group }}
    - mode: 640
    - template: jinja
    - defaults:
        datacenter: {{ datacenter|upper() }}
        node_name: {{ node_name }}
        data_dir: {{ data_dir }}
        client_ip: {{ client_ip }}
        bind_ip: {{ bind_ip }}
        log_level: {{ log_level }}
        encrypt_key: {{ consul_key }}
        consul_server: {{ consul_server }}
        client_token: {{ client_token }}
        key_file: {{ certs_dir }}/{{ cert }}.key
        cert_file: {{ certs_dir }}/{{ cert }}_full.pem
        ca_file: {{ ca_file }}

consul_service:
  file.managed:
    - name: /etc/systemd/system/consul.service
    - source: salt://consul/files/consul_service.jinja
    - user: {{ user }}
    - group: {{ group }}
    - mode: 0644
    - template: jinja
