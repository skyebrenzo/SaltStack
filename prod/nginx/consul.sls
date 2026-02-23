{#
 # Description:
 #   - this state generates the non-sensitive, pod-specific, nginx-related config values
 #   - this state then loads these generated values into consul under the "/gen" path
-#}
{% from 'common/env_vars.sls' import env,hostname,domain,user,group,
                                     client_short,pod_name,
                                     pod_defaults,pod_config,cloud_provider %}

{% set nginx_user  =  'nginx' %}
{% set nginx_group =  'nginx' %}
{% set certs_dir = '/data/nginx/certs' %}
{% set logs_dir = '/data/nginx/log' %}
{% set conf_dir = '/etc/nginx/conf.d' %}

{% set elb_external = salt['grains.get']('elb_external', client_short) %}
{% set redirect_ssl_url = 'https://' + elb_external + '.' + domain %}

{% set vanity_name_cert = salt ['pillar.get'](pod_defaults + ':vanity_name_cert', 'elk-fe.crt') %}
{% set vanity_name_cert = salt ['pillar.get'](pod_config   + ':vanity_name_cert',  vanity_name_cert) %}

{% set vanity_name_key = salt ['pillar.get'](pod_defaults + ':vanity_name_key', 'elk-fe.key') %}
{% set vanity_name_key = salt ['pillar.get'](pod_config   + ':vanity_name_key',  vanity_name_key) %}

{# -#}
{# Consul Settings -#}
{# -#}
{% set consul_load_dir = '/data/consul/load/nginx' %}
{% set consul_rest_uri = 'http://consul-' + env + '.symphony.com:8500/v1/kv' %}
{% set consul_gen_nginx_uri = consul_rest_uri + '/gen/' + env + '/pods/' + pod_name + '/nginx' %}

{% set consul_boot = salt['grains.get']('consul_boot', False) %}

{% if consul_boot == True %}

nginx_consul_start:
  cmd.run:
    - name: echo "loading nginx configs to consul..."

nginx_consul_dirs:
  file.directory:
    - name: {{ consul_load_dir }}
    - makedirs: True
    - user: {{ user }}
    - group: {{ group }}
    - dir_mode: 750
    - file_mode: 640
    - recurse:
      - user
      - group
      - mode

nginx_consul_tomcat_proxy_conf:
  file.managed:
    - name: {{ consul_load_dir }}/tomcat_proxy.conf
    - source: salt://nginx/files/nginx_tomcat_proxy.jinja
    - template: jinja
    - defaults:
        vanity_name_cert: {{ certs_dir }}/{{ vanity_name_cert }}
        vanity_name_key:  {{ certs_dir }}/{{ vanity_name_key }}

nginx_consul_gen_tomcat_proxy_conf:
  http.query:
    - name: {{ consul_gen_nginx_uri }}/tomcat_proxy_conf
    - method: 'PUT'
    - data_file: {{ consul_load_dir }}/tomcat_proxy.conf
    - status: 200

{% else %}

nginx_consul_noop:
  cmd.run:
    - name: echo "consul_boot grain is not set:"" skipping..."

{% endif %}
