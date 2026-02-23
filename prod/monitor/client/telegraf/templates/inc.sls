{#
  Telegraf configs, read from pod_defaults and pod pillar
  They can be imported and used on other states/templates
#}
{% from 'common/env_vars.sls' import env,pod_defaults,hostname_prefix,pod_region,pod_short,pod_group,pod_instance,pod_type,pod_config,stype,pod_name,hostname -%}

{% set telegraf_version = '0:1.7.2-1' %}

{% set component_node_type = salt['pillar.get'](pod_defaults + ':telegraf:component_node_type', 'pod') %}
{% set component_node_type = salt['pillar.get'](pod_config + ':telegraf:component_node_type', component_node_type) %}

{% set db_component_user = 'telegraf' %}

{% set db_component_passwd = 'metrics$453' %}


{% set db_component = salt['pillar.get'](pod_defaults + ':telegraf:db_component', 'telegraf') %}
{% set db_component = salt['pillar.get'](pod_config + ':telegraf:db_component', db_component) %}

{% set component_db_policy = salt['pillar.get'](pod_defaults + ':telegraf:component_db_policy', 'autogen') %}
{% set component_db_policy = salt['pillar.get'](pod_config + ':telegraf:component_db_policy', component_db_policy) %}

{% set influx_host = salt['pillar.get'](pod_defaults + ':monitoring:influxdb_host', '') -%}
{% set influxdb_port = salt['pillar.get'](pod_defaults + ':monitoring:influxdb_port', '') -%}
{% set influxdb_protocol = salt['pillar.get'](pod_defaults + ':monitoring:influxdb_protocol', '') -%}
{% set influxdb_username = salt['pillar.get'](pod_defaults + ':monitoring:influxdb_username', '') -%}
{% set influxdb_password = salt['pillar.get'](pod_defaults + ':monitoring:influxdb_password', '') -%}

{% set grafana_host = salt['pillar.get'](pod_defaults + ':monitoring:grafana_host', '') -%}
{% set grafana_username = salt['pillar.get'](pod_defaults + ':monitoring:grafana_username', '') -%}
{% set grafana_password = salt['pillar.get'](pod_defaults + ':monitoring:grafana_password', '') -%}
{% set grafana_protocol = salt['pillar.get'](pod_defaults + ':monitoring:grafana_protocol', 'https') -%}

{#
{% set influx_host = 'sym-infra-%s-ause1-influx1.symphony.com' % env -%}
{% if env == 'stage'  -%}
  {% set influx_host = 'sym-infra-%s-ause1-influx1.symphony.com' % 'prod' -%}
{% elif env == 'prod'  -%}
  {% set influx_host = salt['pillar.get'](pod_defaults + ':telegraf:influx_host', influx_host) -%}
  {% set influx_host = salt['pillar.get'](pod_config + ':telegraf:influx_host', influx_host) -%}
{% endif -%}
#}

{% set telegraf_ssl_ca = '/etc/telegraf/ca.pem' %}
{% set telegraf_ssl_cert = '/etc/telegraf/cert.pem' %}
{% set telegraf_ssl_key = '/etc/telegraf/key.pem' %}
{% set telegraf_insecure_verify = false %}
{% set telegraf_log_file = '/data/telegraf/log/telegraf.log' %}
