{% from 'common/env_vars.sls' import env,stype,os,hostname,domain,pod_config,pod_defaults %}
{% from 'infra/security/assets/inc.sls'                 import security_apps_dir %}
{% from 'infra/security/assets/services/tomcat/inc.sls' import truststore_pw, keystore_pw %}

{% set user   = 'kafka' %}
{% set group  = 'kafka' %}

{% set pod             = salt['grains.get']('pod', '') %}
{% set kafka_broker_id = salt['grains.get']('kafka_broker_id', '0') %}
{% set kafka_server    = hostname + '.' + domain %}

{% set zk_list         = salt['grains.get']('zookeepers', '') %}
{% set separator       = '.' + domain + ':2181,' %}
{% set zk_quorum       = zk_list|join(separator) + '.' + domain + ':2181' %}

{% set rack_id         = 'None' %}

{% set service_kafka_vers = salt['pillar.get'](pod_config + ':service_kafka_vers') %}
{% if service_kafka_vers is not defined or service_kafka_vers == '' %}
    {% set service_kafka_vers = salt['pillar.get'](pod_defaults + ':service_kafka_vers') %}
{% endif %}

# ==========================================================
# Certs & Keystores
# ==========================================================
include:
  - infra.security.assets.inc

{% if service_kafka_vers.startswith('1:0.8') %}
    {% set kafka_server_file = 'server_v08.jinja' %}
    {% set truststore        = '' %}
    {% set keystore          = '' %}
{% else %}
    {% set kafka_server_file = 'server_v010.jinja' %}
    {% set rack_id           = salt['grains.get']('pod_availability_zone') %}
    {% if rack_id == '' %}
        {% set rack_id = 'None ' %}
    {% endif %}

    {# NOTE: starting from kafka v0.10.0, we use the tomcat keystore #}
    {% set truststore    = '/data/kafka/certs/tomcat.keystore' %}
    {% set keystore      = '/data/kafka/certs/tomcat.keystore' %}
{% endif %}

## ==========================================================
## Certs
## ==========================================================

{% if env == 'dev' %}
    {% set enable_kafka_metrics = True %}
{% else %}
    {% set enable_kafka_metrics = False %}
{% endif %}

{% set enable_kafka_metrics = salt['pillar.get'](pod_defaults + ':enable_kafka_metrics', enable_kafka_metrics) %}
{% set enable_kafka_metrics = salt['pillar.get'](pod_config + ':enable_kafka_metrics', enable_kafka_metrics) %}

{% set kafka_heap_opts = salt['pillar.get'](pod_defaults + ':kafka_heap_opts', '') %}
{% set kafka_heap_opts = salt['pillar.get'](pod_config + ':kafka_heap_opts', kafka_heap_opts) %}

{% set kafka_jmx_port = salt['pillar.get'](pod_config + ':kafka_jmx_port', '') %}

## ==========================================================
## Certs
## ==========================================================
kafka_install_server_cert:
  file.managed:
    - name: /data/kafka/config/server.keystore
    - source: salt://_a_binaries/certs/{{ security_apps_dir }}/tomcat/tomcat.keystore
    - user: {{ user }}
    - group: {{ group }}
    - mode: 640

kafka_install_client_cert:
  file.managed:
    - name: /data/kafka/config/client.keystore
    - source: salt://_a_binaries/certs/{{ security_apps_dir }}/tomcat/tomcat.keystore
    - user: {{ user }}
    - group: {{ group }}
    - mode: 640

kafka_config:
  file.managed:
    - name: /data/kafka/config/server.properties
    - source: salt://kafka/files/{{ kafka_server_file }}
    - user: {{ user }}
    - group: {{ group }}
    - mode: 640
    - template: jinja
    - defaults:
        kafka_broker_id: {{ kafka_broker_id }}
        kafka_port: {{ pillar['kafka']['port'] }}
        kafka_server: {{ kafka_server }}
        rack_id: {{ rack_id }}
        zk_quorum: {{ zk_quorum }}
        truststore: {{ truststore }}
        truststore_pw: {{ truststore_pw }}
        keystore: {{ keystore }}
        keystore_pw: {{ keystore_pw }}
        enable_kafka_metrics: {{ enable_kafka_metrics }}

kafka_env:
  file.managed:
    - name: /data/kafka/config/environment.properties
    - source: salt://kafka/files/environment.jinja
    - user: {{ user }}
    - group: {{ group }}
    - mode: 640
    - template: jinja
    - defaults:
        kafka_jmx_port: {{ kafka_jmx_port }}
        enable_kafka_metrics: {{ enable_kafka_metrics }}

{% if service_kafka_vers.startswith('1:0.8') %}
kafka_server_sec_props:
  file.managed:
    - name: /data/kafka/config/server.security.properties
    - source: salt://kafka/files/server_sec_props.jinja
    - user: {{ user }}
    - group: {{ group }}
    - mode: 640
    - template: jinja
    - defaults:
        keystore_pw: {{ keystore_pw }}
        truststore_pw: {{ truststore_pw }}
{% endif %}

kafka_server_start_sh:
  file.managed:
    - name: /opt/kafka/bin/kafka-server-start.sh
    - source: salt://kafka/files/kafka-server-start.jinja
    - user: {{ user }}
    - group: {{ group }}
    - mode: 750

{% if service_kafka_vers.startswith('1:0.8') %}
kafka_server_run_class_sh_08:
  file.managed:
    - name: /opt/kafka/bin/kafka-run-class.sh
    - source: salt://kafka/files/kafka-run-class-v08.jinja
    - user: {{ user }}
    - group: {{ group }}
    - mode: 750
    - template: jinja
    - defaults:
        hostname: {{ hostname }}
        enable_kafka_metrics: {{ enable_kafka_metrics }}
        kafka_heap_opts: {{ kafka_heap_opts }}
{% else %}
kafka_server_run_class_sh_010:
  file.managed:
    - name: /opt/kafka/bin/kafka-run-class.sh
    - source: salt://kafka/files/kafka-run-class-v010.jinja
    - user: {{ user }}
    - group: {{ group }}
    - mode: 750
    - template: jinja
    - defaults:
        hostname: {{ hostname }}
        enable_kafka_metrics: {{ enable_kafka_metrics }}
        kafka_heap_opts: {{ kafka_heap_opts }}
{% endif %}

{% if enable_kafka_metrics == True %}
kafka_jolokia_agent_install:
  pkg.installed:
    - name: jolokia_agent
    - fromrepo: symphony_es_monitoring_tools

statsd_agent_install:
  pkg.installed:
    - name: java_statsd_client
    - fromrepo: symphony_es_monitoring_tools

kafka_metrics_install:
  pkg.installed:
    - name: kafka_statsd_metrics
    - fromrepo: symphony_es_monitoring_tools

kafka_jolokia_agent_perms:
  file.managed:
    - name: /data/jolokia/jolokia-jvm-1.3.3-agent.jar
    - mode: 644
{% endif %}

