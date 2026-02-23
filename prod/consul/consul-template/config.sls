{% from 'common/env_vars.sls' import env,hostname,short_region,
                                     stype,pod_defaults,domain %}

{% set user = 'consul' %}
{% set group = 'consul' %}

{% set ct_conf_dir = '/data/consul-template/conf' %}
{% set ct_templates_dir = '/data/consul-template/templates' %}

{% set consul_server = "consul-" + env + '.' + domain %}
{% set vault_server = "vault-" + env + '.' + domain %}
{% set vault_token = salt['pillar.get'](pod_defaults + ':vault_token') %}

consul_template_conf_tomcat:
  file.managed:
    - name: {{ ct_conf_dir }}/tomcat.hcl
    - source: salt://consul/consul-template/conf/tomcat.hcl
    - user: {{ user }}
    - group: {{ group }}
    - mode: 640

consul_template_conf_tomcat_consul_server:
  file.replace:
    - name: {{ ct_conf_dir }}/tomcat.hcl
    - pattern: <REPLACE_ME_CONSUL_SERVER>
    - repl: {{ consul_server }}

consul_template_conf_tomcat_vault_server:
  file.replace:
    - name: {{ ct_conf_dir }}/tomcat.hcl
    - pattern: <REPLACE_ME_VAULT_SERVER>
    - repl: {{ vault_server }}

consul_template_conf_tomcat_vault_token:
  file.replace:
    - name: {{ ct_conf_dir }}/tomcat.hcl
    - pattern: <REPLACE_ME_VAULT_TOKEN>
    - repl: {{ vault_token }}
    - show_changes: False

consul_template_tomcat_environment_sh:
  file.managed:
    - name: /data/consul-template/templates/tomcat/environment.ctmpl
    - source: salt://consul/consul-template/templates/tomcat/environment_short.ctmpl
    - user: {{ user }}
    - group: {{ group }}
    - mode: 640

{# TODO: still need to implement systemd service for consul-template daemon
consul_template_service:
  file.managed:
    - name: /etc/systemd/system/consul-template.service
    - source: salt://consul/consul-template/files/consul_template_service.jinja
    - user: {{ user }}
    - group: {{ group }}
    - mode: 0644
    - template: jinja
-#}
