{% from 'common/env_vars.sls' import env,stype,
                                     pod_name,pod_defaults,pod_config,
                                     cloud_provider %}

{% from 'nginx/inc.sls' import user,group,logs_dir,conf_dir,certs_dir %}

{% if stype == 'log-collector' or 'log-collector' in stype %}

{% set kibana_cloud_url = salt['pillar.get'](pod_defaults + ':kibana_cloud_url') %}
{% set nginx_kibana_cert = salt['pillar.get'](pod_defaults + ':nginx_kibana_cert', '') %}
{% set nginx_kibana_key = salt['pillar.get'](pod_defaults + ':nginx_kibana_key', '') %}
{% set kibana_certs = salt['pillar.get'](pod_defaults + ':nginx_kibana_certs_dir', '') %}
{% set certs = [ kibana_certs ] %}

{% set nameservers_list = salt['grains.get']('dns:nameservers') %}
{% if (nameservers_list is defined) and nameservers_list %}
{% set nameserver = nameservers_list[0] %}
{% endif %}


nginx_kibana_certs:
  file.recurse:
    - name: {{ certs_dir }}
    - source: salt://_a_binaries/certs/sym_infra_{{env}}_wildcard
    - user: {{ user }}
    - group: {{ group }}
    - dir_mode: 0755
    - file_mode: 0440
    - include_empty: True

nginx_default_conf:
  file.managed:
    - name: /etc/nginx/nginx.conf
    - source: salt://nginx/files/nginx_default_config.jinja
    - user: {{ user }}
    - group: {{ group }}
    - mode: 0440
    - template: jinja
    - defaults:
        pod_name: {{ pod_name }}
        cloud_provider: {{ cloud_provider }}

nginx_config_kibana_conf:
  file.managed:
    - name: {{conf_dir}}/kibana.conf
    - source: salt://elk/collector/files/nginx_kibana.conf.jinja
    - user: nginx
    - group: nginx
    - mode: 0644
    - template: jinja
    - defaults:
        kibana_cloud_url: {{ kibana_cloud_url }}
        ssl_cert: {{ certs_dir }}/{{ nginx_kibana_cert }}
        ssl_key: {{ certs_dir }}/{{ nginx_kibana_key }}
        logs_dir: {{ logs_dir }}
        env: {{ env }}
        nameserver: {{ nameserver }}

{% endif %} {# if stype #}

