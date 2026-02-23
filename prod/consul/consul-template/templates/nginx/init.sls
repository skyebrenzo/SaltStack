{#
 # Description:
 #   - this state loads the consul-template templates into consul
 #   - these templates are loaded under the "/consul-template" path
 #
-#}
{% from 'common/env_vars.sls' import env,user,group %}
{% from 'consul/consul-template/inc.sls' import template_dir,consul_rest_uri %}

{% set consul_ct_nginx_uri = consul_rest_uri + '/consul-template/' + env + '/nginx' %}

consul_template_nginx_dir:
  file.directory:
    - name: {{ template_dir }}/nginx
    - user: {{ user }}
    - group: {{ group }}
    - mode: 640
    - makedirs: True

consul_template_nginx_conf_aws:
  file.managed:
    - name: {{ template_dir }}/nginx/nginx_conf_aws.ctmpl
    - source: salt://consul/consul-template/templates/nginx/nginx_conf_aws.ctmpl
    - user: {{ user }}
    - group: {{ group }}
    - mode: 640

consul_template_nginx_conf_aws_load:
  http.query:
    - name: {{ consul_ct_nginx_uri }}/nginx_conf_aws
    - method: 'PUT'
    - data_file: {{ template_dir }}/nginx/nginx_conf_aws.ctmpl
    - status: 200

consul_template_nginx_conf_gcp:
  file.managed:
    - name: {{ template_dir }}/nginx/nginx_conf_gcp.ctmpl
    - source: salt://consul/consul-template/templates/nginx/nginx_conf_gcp.ctmpl
    - user: {{ user }}
    - group: {{ group }}
    - mode: 640

consul_template_nginx_conf_gcp_load:
  http.query:
    - name: {{ consul_ct_nginx_uri }}/nginx_conf_gcp
    - method: 'PUT'
    - data_file: {{ template_dir }}/nginx/nginx_conf_gcp.ctmpl
    - status: 200

consul_template_nginx_default_conf:
  file.managed:
    - name: {{ template_dir }}/nginx/default_conf.ctmpl
    - source: salt://consul/consul-template/templates/nginx/default_conf.ctmpl
    - user: {{ user }}
    - group: {{ group }}
    - mode: 640

consul_template_nginx_default_conf_load:
  http.query:
    - name: {{ consul_ct_nginx_uri }}/default_conf
    - method: 'PUT'
    - data_file: {{ template_dir }}/nginx/default_conf.ctmpl
    - status: 200

consul_template_nginx_tomcat_proxy_conf:
  file.managed:
    - name: {{ template_dir }}/nginx/tomcat_proxy_conf.ctmpl
    - source: salt://consul/consul-template/templates/nginx/tomcat_proxy_conf.ctmpl
    - user: {{ user }}
    - group: {{ group }}
    - mode: 640

consul_template_nginx_tomcat_proxy_conf_load:
  http.query:
    - name: {{ consul_ct_nginx_uri }}/tomcat_proxy_conf
    - method: 'PUT'
    - data_file: {{ template_dir }}/nginx/tomcat_proxy_conf.ctmpl
    - status: 200

