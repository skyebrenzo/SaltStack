{% from 'common/env_vars.sls' import env,stype %}
{% from 'nginx/inc.sls' import user,group,conf_dir,
                               certs_dir,cert %}

{% if stype == 'ensrapi' or 'ensrapi' in stype %}

nginx_ensrapi_public_cert:
  file.managed:
    - name: {{ certs_dir }}/symphony-public-chain.pem
    - source: salt://_a_binaries/certs/{{ cert }}/symphony-public-chain.pem
    - user: {{ user }}
    - group: {{ group }}
    - dir_mode: 0755
    - file_mode: 0440

nginx_ensrapi_private_cert:
  file.managed:
    - name: {{ certs_dir }}/symphony-private.pem
    - source: salt://_a_binaries/certs/{{ cert }}/symphony-private.pem
    - user: {{ user }}
    - group: {{ group }}
    - dir_mode: 0755
    - file_mode: 0440

nginx_ensrapi_default_config:
  file.managed:
    - name: /etc/nginx/nginx.conf
    - source: salt://nginx/files/nginx_ensrapi_default.conf
    - mode: 0440

nginx_ensrapi_config:
  file.managed:
    - name: {{ conf_dir }}/ensrapi_proxy.conf
    - source: salt://nginx/files/nginx_ensrapi_conf.jinja
    - mode: 0440
    - template: jinja

nginx_ensrapi_remove_default_config:
  file.absent:
    - name: {{ conf_dir }}/default.conf

{% endif %} {# if stype #}

