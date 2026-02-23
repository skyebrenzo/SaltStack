{% if splunk_type is undefined %}
  {% set stype = salt['grains.get']('stype', []) %}
  {% if 'splunk-heavy-forwarder' in stype %}
    {% set splunk_type = 'heavy-forwarder' %}
  {% elif 'splunk-deployment-server' in stype %}
    {% set splunk_type = 'deployment-server' %}
  {% elif 'splunk-enterprise' in stype %}
    {% set splunk_type = 'enterprise' %}
  {% else %}
    {% set splunk_type = 'universal-forwarder' %}
  {% endif %}
{% endif %}

{##### COMMON #####}
{% set splunk_admin_username = salt['pillar.get']('splunk:auth:username', 'admin') %}
{% set splunk_admin_password = salt['pillar.get']('splunk:auth:password', 'pass') %}
{% set splunk_hf_url_host = salt['pillar.get']('splunk:hf_url:host', 'hf_url') %}
{% set splunk_hf_url_port = salt['pillar.get']('splunk:hf_url:port', '9997') %}

{% set splunk_system_user = 'splunk' %}
{% set splunk_system_group = 'splunk' %}

{% set splunk_env = salt['grains.get']('env', 'dev') %}

{##### SPLUNK TYPE #####}
{% if splunk_type == 'universal-forwarder' %}
  {% set rpm_name = 'splunkforwarder' %}
{% else %}
  {% set rpm_name = 'splunk' %}
{% endif %}

{% if rpm_name == 'splunkforwarder' %}
  {% set systemd_name = 'SplunkForwarder' %}
  {% set splunk_dir = 'splunkforwarder' %}
{% else %}
  {% set systemd_name = 'Splunkd' %}
  {% set splunk_dir = 'splunk' %}
{% endif %}

{##### PILLAR VARS #####}
{% if splunk_type == 'heavy-forwarder' %}
  {# heavy-forwarder #}
  {% set splunk_deployment_server_host = salt['pillar.get']('splunk:deployment_server:host', 'deployment-server') %}
  {% set splunk_deployment_server_port = salt['pillar.get']('splunk:deployment_server:port', '8089') %}
{% elif splunk_type == 'deployment-server' %}

{% elif splunk_type == 'enterprise' %}

{% else %}
  {# universal-forwarder #}
  {% set splunk_deployment_server_host = salt['pillar.get']('splunk:deployment_server:host', 'deployment-server') %}
  {% set splunk_deployment_server_port = salt['pillar.get']('splunk:deployment_server:port', '8089') %}
{% endif %}

{##### AUTO-GENERATED #####}
{% set splunk_path = '/opt/' + splunk_dir %}
{% set splunk_bin = splunk_path + '/bin/splunk' %}
{% set splunk_deploy_app_path = splunk_path + '/etc/deployment-apps' %}

{% set splunk_bin_auth = '-auth ' + splunk_admin_username + ':' + splunk_admin_password %}
