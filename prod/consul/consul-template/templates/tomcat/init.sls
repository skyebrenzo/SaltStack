{#
 # Description:
 #   - this state loads the consul-template templates into consul
 #   - these templates are loaded under the "/consul-template" path
 #
-#}
{% from 'common/env_vars.sls' import env,user,group %}
{% from 'consul/consul-template/inc.sls' import template_dir,consul_rest_uri %}

{% set consul_ct_tomcat_uri = consul_rest_uri + '/consul-template/' + env + '/tomcat' %}

consul_template_dir:
  file.directory:
    - name: {{ template_dir }}/tomcat
    - user: {{ user }}
    - group: {{ group }}
    - mode: 640
    - makedirs: True

consul_template_tomcat_catalina_opts_top:
  file.managed:
    - name: {{ template_dir }}/tomcat/catalina_opts_top.ctmpl
    - source: salt://consul/consul-template/templates/tomcat/catalina_opts_top.ctmpl
    - user: {{ user }}
    - group: {{ group }}
    - mode: 640

consul_template_tomcat_catalina_opts_top_load:
  http.query:
    - name: {{ consul_ct_tomcat_uri }}/catalina_opts_top
    - method: 'PUT'
    - data_file: {{ template_dir }}/tomcat/catalina_opts_top.ctmpl
    - status: 200

consul_template_tomcat_environment_sh:
  file.managed:
    - name: {{ template_dir }}/tomcat/environment_sh.ctmpl
    - source: salt://consul/consul-template/templates/tomcat/environment_sh.ctmpl
    - user: {{ user }}
    - group: {{ group }}
    - mode: 640

consul_template_tomcat_environment_sh_load:
  http.query:
    - name: {{ consul_ct_tomcat_uri }}/environment_sh
    - method: 'PUT'
    - data_file: {{ template_dir }}/tomcat/environment_sh.ctmpl
    - status: 200

consul_template_tomcat_service_config_props:
  file.managed:
    - name: {{ template_dir }}/tomcat/service_config_props.ctmpl
    - source: salt://consul/consul-template/templates/tomcat/service_config_props.ctmpl
    - user: {{ user }}
    - group: {{ group }}
    - mode: 640

consul_template_tomcat_service_config_props_load:
  http.query:
    - name: {{ consul_ct_tomcat_uri }}/service_config_props
    - method: 'PUT'
    - data_file: {{ template_dir }}/tomcat/service_config_props.ctmpl
    - status: 200

consul_template_tomcat_client_sec_props:
  file.managed:
    - name: {{ template_dir }}/tomcat/client_sec_props.ctmpl
    - source: salt://consul/consul-template/templates/tomcat/client_sec_props.ctmpl
    - user: {{ user }}
    - group: {{ group }}
    - mode: 640

consul_template_tomcat_client_sec_props_load:
  http.query:
    - name: {{ consul_ct_tomcat_uri }}/client_sec_props
    - method: 'PUT'
    - data_file: {{ template_dir }}/tomcat/client_sec_props.ctmpl
    - status: 200

consul_template_tomcat_catalina_props:
  file.managed:
    - name: {{ template_dir }}/tomcat/catalina_props.ctmpl
    - source: salt://consul/consul-template/templates/tomcat/catalina_props.ctmpl
    - user: {{ user }}
    - group: {{ group }}
    - mode: 640

consul_template_tomcat_catalina_props_load:
  http.query:
    - name: {{ consul_ct_tomcat_uri }}/catalina_props
    - method: 'PUT'
    - data_file: {{ template_dir }}/tomcat/catalina_props.ctmpl
    - status: 200

consul_template_tomcat_context_xml:
  file.managed:
    - name: {{ template_dir }}/tomcat/context_xml.ctmpl
    - source: salt://consul/consul-template/templates/tomcat/context_xml.ctmpl
    - user: {{ user }}
    - group: {{ group }}
    - mode: 640

consul_template_tomcat_context_xml_load:
  http.query:
    - name: {{ consul_ct_tomcat_uri }}/context_xml
    - method: 'PUT'
    - data_file: {{ template_dir }}/tomcat/context_xml.ctmpl
    - status: 200

consul_template_tomcat_server_xml:
  file.managed:
    - name: {{ template_dir }}/tomcat/server_xml.ctmpl
    - source: salt://consul/consul-template/templates/tomcat/server_xml.ctmpl
    - user: {{ user }}
    - group: {{ group }}
    - mode: 640

consul_template_tomcat_server_xml_load:
  http.query:
    - name: {{ consul_ct_tomcat_uri }}/server_xml
    - method: 'PUT'
    - data_file: {{ template_dir }}/tomcat/server_xml.ctmpl
    - status: 200

consul_template_tomcat_log4j2_xml:
  file.managed:
    - name: {{ template_dir }}/tomcat/log4j2_xml.ctmpl
    - source: salt://consul/consul-template/templates/tomcat/log4j2_xml.ctmpl
    - user: {{ user }}
    - group: {{ group }}
    - mode: 640

consul_template_tomcat_log4j2_xml_load:
  http.query:
    - name: {{ consul_ct_tomcat_uri }}/log4j2_xml
    - method: 'PUT'
    - data_file: {{ template_dir }}/tomcat/log4j2_xml.ctmpl
    - status: 200

consul_template_tomcat_rewrite_conf:
  file.managed:
    - name: {{ template_dir }}/tomcat/rewrite_conf.ctmpl
    - source: salt://consul/consul-template/templates/tomcat/rewrite_conf.ctmpl
    - user: {{ user }}
    - group: {{ group }}
    - mode: 640

consul_template_tomcat_rewrite_conf_load:
  http.query:
    - name: {{ consul_ct_tomcat_uri }}/rewrite_conf
    - method: 'PUT'
    - data_file: {{ template_dir }}/tomcat/rewrite_conf.ctmpl
    - status: 200

