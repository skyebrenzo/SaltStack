{% from 'common/env_vars.sls' import env,hostname,domain,stype,
                                     pod_name,pod_type,pod_defaults,pod_config %}

{% from 'nginx/inc.sls' import user,group,conf_dir,
                               webapps_conf_dir,micros_conf_dir,
                               vanity_name,cep %}

{% set disable_for_cep = False %}
{% set pod_url = vanity_name + '.' + domain %}

{% if stype == 'nginx' or 'nginx' in stype %} #{

{% if pod_type == 'chat' or pod_type == 'cep' %}
{% set micro_services_default_map = salt['pillar.get']('micro_services:default', {}) %}
{% set micro_services_map = salt['pillar.get']('micro_services:single:' + pod_name + ':services_list', {}) %}
{% elif pod_type == 'mt' %}
{% set micro_services_default_map = {} %}
{% set micro_services_map = salt['pillar.get']('micro_services:multi:services_list', {}) %}
{% else %}
{% set micro_services_default_map = {} %}
{% set micro_services_map = {} %}
{% endif %}

nginx_micros_clean_configs:
  cmd.run:
    - name: rm -f {{ micros_conf_dir }}/micros_*.conf

nginx_micros_pod_type:
  cmd.run:
    - name: echo "pod_type:"" {{ pod_type }}"

{% set tenant_id = salt['pillar.get'](pod_config +':tenant_id', '') %}

{% if env == 'prod' %}
{% set dns_suffix = '.p.isym.io' %}
{% elif env == 'uat' %}
{% set dns_suffix = '.u.isym.io' %}
{% elif env == 'stage' %}
{% set dns_suffix = '.s.isym.io' %}
{% elif env == 'qa' %}
{% set dns_suffix = '.q.isym.io' %}
{% else %}
{% set dns_suffix = '.d.isym.io' %}
{% endif %}

{% set install_keymanager = salt['pillar.get'](pod_defaults + ':install_keymanager', True) %}
{% set install_keymanager = salt['pillar.get'](pod_config + ':install_keymanager', install_keymanager) %}

{% for service_key, service_props in micro_services_default_map.items() %}

{% if 'path' in service_props and (((tenant_id is defined) and tenant_id) or 'url' in service_props ) %}
{% set service_path = service_props['path'] %}

{% if 'url' in service_props %}
{% set service_url = service_props['url'] %}
{% else %}
{% set service_url = 'https://'+tenant_id+dns_suffix %}
{% endif %}

{% if 'proxy_read_timeout' in service_props %}
{% set proxy_read_timeout = service_props['proxy_read_timeout'] %}
{% else %}
{% set proxy_read_timeout = '' %}
{% endif %}

{% if 'no_auth' in service_props %}
{% set service_no_auth = service_props['no_auth'] in ['true', 'True', 't', '1'] %}
{% else %}
{% set service_no_auth = False %}
{% endif %}

nginx_micros_{{ service_key }}:
  file.managed:
    - name: {{ micros_conf_dir }}/micros_{{ service_key }}.conf
    - source: salt://nginx/microservices/templates/nginx_default_micros.jinja
    - user: {{ user }}
    - group: {{ group }}
    - mode: 664
    - template: jinja
    - defaults:
        cep: {{ cep }}
        disable_for_cep: {{ disable_for_cep }}
        pod_name: '{{ pod_name }}'
        proxy_read_timeout: '{{ proxy_read_timeout }}'
        service_key: '{{ service_key }}'
        service_path: '{{ service_path }}'
        service_url: '{{ service_url }}'
        service_no_auth: {{ service_no_auth }}

{% else %}   # else not check required path and tenant_id
nginx_micros_{{ service_key }}_error:
  cmd.run:
    - name: echo "path undefined or tenant_id('{{ tenant_id }}') not in pillar and no URL!" ; exit 1
{% endif %}  # check required path and tenant_id
{% endfor %} # default_map

{% for service_name, service_props in micro_services_map.items() %}

{% set service_url = service_props['url'] %}
{% if 'path' in service_props %}
{% set service_path = service_props['path'] %}
{% else %}
{% set service_path = service_name %}
{% endif %}

{% if 'proxy_read_timeout' in service_props %}
{% set proxy_read_timeout = service_props['proxy_read_timeout'] %}
{% else %}
{% set proxy_read_timeout = '' %}
{% endif %}

{% if 'no_auth' in service_props %}
{% set service_no_auth = service_props['no_auth'] in ['true', 'True', 't', '1'] %}
{% else %}
{% set service_no_auth = False %}
{% endif %}

nginx_micros_{{ service_name }}_test1:
  cmd.run:
    - name: 'echo "service_name: {{ service_name }}"'

nginx_micros_{{ service_name }}_test2:
  cmd.run:
    - name: 'echo "service_url: {{ service_url }}"'

nginx_micros_{{ service_name }}_test3:
  cmd.run:
    - name: 'echo "proxy_read_timeout: {{ proxy_read_timeout }}"'

nginx_micros_{{ service_name }}_test4:
  cmd.run:
    - name: 'echo "pod_name: {{ pod_name }}"'

{% if service_name != 'agent' or (service_name == 'agent' and install_keymanager == True) %}
nginx_micros_{{ service_name }}:
  file.managed:
    - name: {{ micros_conf_dir }}/micros_{{ service_name }}.conf
    - source: salt://nginx/microservices/templates/nginx_micros.jinja
    - user: {{ user }}
    - group: {{ group }}
    - mode: 664
    - template: jinja
    - defaults:
        webapp_name: '{{ service_name }}'
        vanity_name: '{{ vanity_name }}'
        hostname: '{{ hostname }}'
        cep: {{ cep }}
        disable_for_cep: {{ disable_for_cep }}
        proxy_read_timeout: '{{ proxy_read_timeout }}'
        service_name: '{{ service_name }}'
        service_url: '{{ service_url }}'
        service_path: '{{ service_path }}'
        pod_url: '{{ pod_url }}'
        service_no_auth: {{ service_no_auth }}
{% endif %}

{% endfor %} # pod_specific_map
{% endif %} #} {# if stype #}
