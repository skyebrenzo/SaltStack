{% from 'common/env_vars.sls' import client_short,env,stype,os,hostname,domain,
                                     pod_name,pod_eid,pod_defaults,pod_config %}


#google pubsub
{% set perf_private_key = salt['pillar.get'](pod_defaults + ':performance_analytics:private_key', '') %}
{% set perf_project_id = salt['pillar.get']('performance_analytics:project_id', '') %}
{% set perf_project_id = salt['pillar.get'](pod_defaults + ':performance_analytics:project_id', perf_project_id ) %}
{% set perf_private_key_id = salt['pillar.get']('performance_analytics:private_key_id', '') %}
{% set perf_private_key_id = salt['pillar.get'](pod_defaults + ':performance_analytics:private_key_id', perf_private_key_id ) %}
{% set perf_client_email = salt['pillar.get']('performance_analytics:client_email', '') %}
{% set perf_client_email = salt['pillar.get'](pod_defaults + ':performance_analytics:client_email', perf_client_email ) %}
{% set perf_client_id = salt['pillar.get']('performance_analytics:client_id', '') %}
{% set perf_client_id = salt['pillar.get'](pod_defaults + ':performance_analytics:client_id', perf_client_id ) %}
{% set perf_token_uri = salt['pillar.get']('performance_analytics:token_uri', '') %}
{% set perf_token_uri = salt['pillar.get'](pod_defaults + ':performance_analytics:token_uri', perf_token_uri ) %}
{% set perf_auth_uri = salt['pillar.get']('performance_analytics:auth_uri', '') %}
{% set perf_auth_uri = salt['pillar.get'](pod_defaults + ':performance_analytics:auth_uri', perf_auth_uri ) %}
{% set perf_auth_x509_cert_url = salt['pillar.get']('performance_analytics:auth_provider_x509_cert_url', '') %}
{% set perf_auth_x509_cert_url = salt['pillar.get'](pod_defaults + ':performance_analytics:auth_provider_x509_cert_url', perf_auth_x509_cert_url ) %}
{% set perf_x509_cert_url = salt['pillar.get']('performance_analytics:client_x509_cert_url', '') %}
{% set perf_x509_cert_url = salt['pillar.get'](pod_defaults + ':performance_analytics:client_x509_cert_url', perf_x509_cert_url ) %}



# grab staging details as well in order to deploy corp

{% set stage_perf_private_key = salt['pillar.get'](pod_defaults + ':stage_performance_analytics:stage_private_key', '') %}
{% set stage_perf_project_id = salt['pillar.get']('stage_performance_analytics:stage_project_id', '') %}
{% set stage_perf_project_id = salt['pillar.get'](pod_defaults + ':stage_performance_analytics:stage_project_id', stage_perf_project_id ) %}
{% set stage_perf_private_key_id = salt['pillar.get']('stage_performance_analytics:stage_private_key_id', '') %}
{% set stage_perf_private_key_id = salt['pillar.get'](pod_defaults + ':stage_performance_analytics:stage_private_key_id', stage_perf_private_key_id ) %}
{% set stage_perf_client_email = salt['pillar.get']('stage_performance_analytics:stage_client_email', '') %}
{% set stage_perf_client_email = salt['pillar.get'](pod_defaults + ':stage_performance_analytics:stage_client_email', stage_perf_client_email ) %}
{% set stage_perf_client_id = salt['pillar.get']('stage_performance_analytics:stage_client_id', '') %}
{% set stage_perf_client_id = salt['pillar.get'](pod_defaults + ':stage_performance_analytics:stage_client_id', stage_perf_client_id ) %}
{% set stage_perf_token_uri = salt['pillar.get']('stage_performance_analytics:stage_token_uri', '') %}
{% set stage_perf_token_uri = salt['pillar.get'](pod_defaults + ':stage_performance_analytics:stage_token_uri', stage_perf_token_uri ) %}
{% set stage_perf_auth_uri = salt['pillar.get']('stage_performance_analytics:stage_auth_uri', '') %}
{% set stage_perf_auth_uri = salt['pillar.get'](pod_defaults + ':stage_performance_analytics:stage_auth_uri', stage_perf_auth_uri ) %}
{% set stage_perf_auth_x509_cert_url = salt['pillar.get']('stage_performance_analytics:stage_auth_provider_x509_cert_url', '') %}
{% set stage_perf_auth_x509_cert_url = salt['pillar.get'](pod_defaults + ':stage_performance_analytics:stage_auth_provider_x509_cert_url', stage_perf_auth_x509_cert_url ) %}
{% set stage_perf_x509_cert_url = salt['pillar.get']('stage_performance_analytics:stage_client_x509_cert_url', '') %}
{% set stage_perf_x509_cert_url = salt['pillar.get'](pod_defaults + ':stage_performance_analytics:stage_client_x509_cert_url', stage_perf_x509_cert_url ) %}


#stage values
#influxdb-collector

{% set db_component = salt['pillar.get'](pod_defaults + ':logstashv2:db_component', 'log_collector') %}
{% set db_component = salt['pillar.get'](pod_config + ':logstashv2:db_component', db_component) %}


{% set elastic_cloud_url = salt['pillar.get'](pod_defaults + ':elastic_cloud_url') %}
{% set logstashv2_sqs_key = salt['pillar.get'](pod_defaults + ':logstashv2_sqs_key') %}
{% set logstashv2_sqs_token = salt['pillar.get'](pod_defaults + ':logstashv2_sqs_token') %}
{% set logstashv2_aws_user = salt['pillar.get'](pod_defaults + ':logstashv2_aws_user') %}
{% set logstashv2_aws_url  = salt['pillar.get'](pod_defaults + ':logstashv2_aws_url') %}
{% set logstashv2_queue  = salt['pillar.get'](pod_defaults + ':logstashv2_queue') %}
{% set logstashv2_mongo_queue  = salt['pillar.get'](pod_defaults + ':logstashv2_mongo_queue') %}
{% set logstashv2_tomcat_queue  = salt['pillar.get'](pod_defaults + ':logstashv2_tomcat_queue') %}
{% set logstashv2_hbase_queue  = salt['pillar.get'](pod_defaults + ':logstashv2_hbase_queue') %}
{% set logstashv2_hadoop_queue  = salt['pillar.get'](pod_defaults + ':logstashv2_hadoop_queue') %}
{% set logstashv2_business_queue  = salt['pillar.get'](pod_defaults + ':logstashv2_business_queue') %}
{% set logstashv2_nginx_queue  = salt['pillar.get'](pod_defaults + ':logstashv2_nginx_queue') %}
{% set aws_business_bucket = salt['pillar.get'](pod_defaults + ':aws_buzinfo_s3') %}
{% set template_dir = '/data/logstash/es_templates/' %}
{% set logstashv2_xpod_queue  = salt['pillar.get'](pod_defaults + ':logstashv2_xpod_queue') %}
{% set logstashv2_symmsg_queue  = salt['pillar.get'](pod_defaults + ':logstashv2_symmsg_queue') %}
{% set logstashv2_system_queue  = salt['pillar.get'](pod_defaults + ':logstashv2_system_queue') %}
