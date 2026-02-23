{% from 'common/env_vars.sls' import client_short,env,stype,os,hostname,domain,allinone,allinone_ha,
                                     pod_name,pod_eid,pod_defaults,pod_config,zk_quorum,public_pod %}
{% from 'elk/env_vars.sls' import elk_url, elk_hosts %}
{% from 'monitor/client/telegraf/templates/inc.sls' import
monitoring_host,component_node_type, influx_host,influxdb_port, influxdb_protocol, influxdb_username, influxdb_password, db_component -%}
{% from 'elk/collector/inc.sls' import perf_project_id,elastic_cloud_url,logstashv2_aws_user, logstashv2_aws_url, logstashv2_queue, logstashv2_xpod_queue, logstashv2_tomcat_queue,
                                      logstashv2_nginx_queue, logstashv2_business_queue, logstashv2_hadoop_queue,
                                      logstashv2_hbase_queue, logstashv2_mongo_queue, stage_perf_project_id,
                                      logstashv2_sqs_key,logstashv2_sqs_token,logstashv2_symmsg_queue,logstashv2_system_queue %}
{% set user = 'logstash' %}
{% set group = 'logstash' %}

#google pubsub
{% set pubsub_topic = salt['pillar.get']('performance_analytics:pubsub_topic', 'global_logs_dev') %}
{% set pubsub_topic = salt['pillar.get'](pod_defaults + ':performance_analytics:pubsub_topic', pubsub_topic ) %}
{% set pubsub_bi_topic = salt['pillar.get']('performance_analytics:pubsub_bi_topic', 'bi_events_dev') %}
{% set pubsub_bi_topic = salt['pillar.get'](pod_defaults + ':performance_analytics:pubsub_bi_topic', pubsub_bi_topic ) %}
{% set pubsub_msg_trace_topic = salt['pillar.get']('performance_analytics:pubsub_msg_trace_topic', 'global_msg_trace_dev') %}
{% set pubsub_msg_trace_topic = salt['pillar.get'](pod_defaults + ':performance_analytics:pubsub_msg_trace_topic', pubsub_msg_trace_topic ) %}
{% set pubsub_topic_audit = salt['pillar.get']('performance_analytics:pubsub_topic_audit', 'global-audit-logs') %}
{% set pubsub_topic_audit = salt['pillar.get'](pod_defaults + ':performance_analytics:pubsub_topic_audit', pubsub_topic_audit ) %}
#google stage_pubsub_config
{% set stage_pubsub_topic = salt['pillar.get']('stage_performance_analytics:stage_pubsub_topic', 'global_logs_dev') %}
{% set stage_pubsub_topic = salt['pillar.get'](pod_defaults + ':stage_performance_analytics:stage_pubsub_topic', stage_pubsub_topic ) %}
{% set stage_pubsub_bi_topic = salt['pillar.get']('stage_performance_analytics:stage_pubsub_bi_topic', 'bi_events_dev') %}
{% set stage_pubsub_bi_topic = salt['pillar.get'](pod_defaults + ':stage_performance_analytics:stage_pubsub_bi_topic', stage_pubsub_bi_topic ) %}
{% set stage_pubsub_msg_trace_topic = salt['pillar.get']('stage_performance_analytics:stage_pubsub_msg_trace_topic', 'global_msg_trace_dev') %}
{% set stage_pubsub_msg_trace_topic = salt['pillar.get'](pod_defaults + ':stage_performance_analytics:stage_pubsub_msg_trace_topic', stage_pubsub_msg_trace_topic ) %}
{% set stage_pubsub_topic_audit = salt['pillar.get']('stage_performance_analytics:stage_pubsub_topic_audit', 'global-audit-logs') %}
{% set stage_pubsub_topic_audit = salt['pillar.get'](pod_defaults + ':stage_performance_analytics:stage_pubsub_topic_audit', stage_pubsub_topic_audit ) %}

{% set splunk_hec_endpoint = salt['pillar.get']('splunk:hec:endpoint', 'localhost') %}
{% set splunk_hec_token_tomcat_livecurrent = salt['pillar.get']('splunk:hec:token:tomcat_livecurrent', 'abc') %}
{% set splunk_hec_token_tomcat_catalina = salt['pillar.get']('splunk:hec:token:tomcat_catalina', 'abc') %}
{% set splunk_hec_token_xpod_livecurrent = salt['pillar.get']('splunk:hec:token:xpod_livecurrent', 'abc') %}
{% set splunk_hec_token_nginx_proxy_access = salt['pillar.get']('splunk:hec:token:nginx_proxy_access', 'abc') %}
{% set splunk_hec_token_nginx_proxy_error = salt['pillar.get']('splunk:hec:token:nginx_proxy_error', 'abc') %}
{% set splunk_hec_token_mongo = salt['pillar.get']('splunk:hec:token:mongo', 'abc') %}
{% set splunk_hec_token_hadoop = salt['pillar.get']('splunk:hec:token:hadoop', 'abc') %}
{% set splunk_hec_token_hbase = salt['pillar.get']('splunk:hec:token:hbase', 'abc') %}

{% set aws_firehoses3_region = 'us-east-1' %}

{% set aws_access_key = pillar['pod_defaults']['kinesis_datapipline_producer_access_key'] %}
{% set aws_secret_key = pillar['pod_defaults']['kinesis_datapipline_producer_secret_key'] %}


{% set aws_business_bucket = salt['pillar.get'](pod_defaults + ':aws_buzinfo_s3') %}
{% set aws_corp_business_bucket = salt['pillar.get'](pod_defaults + ':aws_stage_buzinfo_s3', '') %}
{% set template_dir = '/data/logstash/es_templates/' %}


{% set ls_heap_size = salt['pillar.get'](pod_name + ':max_heap_size:logstash', '1') + 'g' %}
{% set region_hash =  salt['random.seed'](range=100, hash=None)  %}

{% if env == 'prod' %}
{% set beats_queue_size = '150gb' %}
{% set queue_size = '10gb' %}
{% else %}
{% set beats_queue_size = '10gb' %}
{% set queue_size = '3gb' %}
{% endif %}


elk_collector_config_dp_conf_dir:
  file.directory:
    - name: /data/logstash/conf.d
    - mode: 755
    - user: {{ user }}
    - group: {{ group }}

elk_collector_config_dp_log_dir:
  file.directory:
    - name: /data/logstash/log
    - mode: 755
    - user: {{ user }}
    - group: {{ group }}

elk_collector_config_dp_patterns_dir:
  file.directory:
    - name: /data/logstash/patterns
    - mode: 755
    - user: {{ user }}
    - group: {{ group }}

elk_collector_config_dp_sincedbs_dir:
  file.directory:
    - name: /data/logstash/sincedbs
    - mode: 755
    - user: {{ user }}
    - group: {{ group }}
    - makedirs: True
    - recurse:
      - user
      - group

elk_collector_config_dp_templates_dir:
  file.directory:
    - name: /data/logstash/es_templates
    - mode: 755
    - user: {{ user }}
    - group: {{ group }}
    - makedirs: True
    - recurse:
      - user
      - group

elk_collector_config_dp_beats_templates_file:
  file.recurse:
    - name: /data/logstash/es_templates/
    - source: salt://elk/collector/files/es_templates/
    - group: {{ group }}
    - dir_mode: 0755
    - file_mode: 0644
    - user: {{ user }}
    - group: {{ group }}

elk_logstash_sleep_cron:
  cron.present:
    - name: "service logstash stop"
    - user: logstash
    - dayweek: 7
    - minute: 58
    - hour: 3

elk_logstash_wakeup_cron:
  cron.present:
    - name: "service logstash start"
    - user: logstash
    - dayweek: 7
    - minute: 50
    - hour: 5

elk_collector_config_dp_certs:
  file.recurse:
    - name: /data/logstash/certs
    - source: salt://_a_binaries/certs/sym_infra_{{env}}_wildcard
    - user: {{ user }}
    - group: {{ group }}
    - dir_mode: 0755
    - file_mode: 0440
    - include_empty: True
    - listen_in:
        - service: logstash

elk_collector_config_dp_properties:
  file.managed:
    - name: /etc/default/logstash
    - source: salt://elk/collector/files/logstash.properties
    - user: {{ user }}
    - group: {{ group }}
    - mode: 0644
    - template: jinja
    - defaults:
        ls_heap_size: {{ ls_heap_size }}
    - listen_in:
        - service: logstash

elk_collector_config_dp_logstash_yml:
  file.managed:
    - name: /data/logstash/logstash.yml
    - source: salt://elk/collector/files/logstash.yml
    - user: {{ user }}
    - group: {{ group }}
    - mode: 0644
    - template: jinja
    - listen_in:
        - service: logstash

elk_collector_config_dp_pipeline:
  file.managed:
    - name: /data/logstash/pipelines.yml
    - source: salt://elk/collector/files/pipelines.yml
    - user: {{ user }}
    - group: {{ group }}
    - mode: 0644
    - template: jinja
    - defaults:
        queue_size: {{queue_size}}
        beats_queue_size: {{beats_queue_size}}
    - listen_in:
        - service: logstash

elk_collector_config_dp_patterns:
  file.recurse:
    - name: /data/logstash/patterns/
    - source: salt://elk/collector/files/patterns
    - user: {{ user }}
    - group: {{ group }}
    - listen_in:
        - service: logstash
    - require:
        - file: elk_collector_config_dp_patterns_dir

elk_collector_config_dp_ingest_conf:
  file.managed:
    - name: /data/logstash/conf.d/ingest.conf
    - source: salt://elk/collector/files/indices/ingest_collector.conf.jinja
    - user: {{ user }}
    - group: {{ group }}
    - mode: 0644
    - template: jinja
    - defaults:
        env: {{ env }}
        logstashv2_sqs_key: {{ logstashv2_sqs_key }}
        logstashv2_sqs_token: {{ logstashv2_sqs_token }}
        logstashv2_aws_user: {{ logstashv2_aws_user }}
        logstashv2_aws_url: {{ logstashv2_aws_url }}
        elastic_cloud_url: {{ elastic_cloud_url }}
        logstash_queue: {{ logstashv2_queue }}
        region_hash: {{ region_hash }}
        template_dir: {{ template_dir }}
    - listen_in:
        - service: logstash

elk_collector_config_dp_log_local_conf:
  file.managed:
    - name: /data/logstash/conf.d/log_local.conf
    - source: salt://elk/collector/files/indices/log_local.conf.jinja
    - user: {{ user }}
    - group: {{ group }}
    - mode: 0644
    - template: jinja
    - defaults:
        env: {{ env }}
        elastic_cloud_url: {{ elastic_cloud_url }}
        template_dir: {{ template_dir }}
    - listen_in:
        - service: logstash

elk_collector_config_gce_rss:
  file.managed:
    - name: /data/logstash/es_templates/perf-gce.json
    - source: salt://elk/collector/files/perf-gce.json.jinja
    - template: jinja
    - file_mode: 0644
    - show_changes: False

{% if env == 'prod' %}
elk_collector_config_gcestage_rss:
  file.managed:
    - name: /data/logstash/es_templates/perf-gce-stage.json
    - source: salt://elk/collector/files/perf-gce-stage.json.jinja
    - template: jinja
    - file_mode: 0644
    - show_changes: False

{% endif %}
elk_collector_config_dp_symmsg_conf:
  file.managed:
    - name: /data/logstash/conf.d/symmsg.conf
    - source: salt://elk/collector/files/indices/symmsg_collector.conf.jinja
    - user: {{ user }}
    - group: {{ group }}
    - mode: 0644
    - template: jinja
    - defaults:
        env: {{ env }}
        pubsub_msg_trace_topic: {{pubsub_msg_trace_topic}}
        pubsub_topic: {{pubsub_topic}}
        perf_project_id: {{perf_project_id}}
        stage_pubsub_msg_trace_topic: {{stage_pubsub_msg_trace_topic}}
        stage_pubsub_topic: {{stage_pubsub_topic}}
        stage_perf_project_id: {{stage_perf_project_id}}
    - listen_in:
        - service: logstash

elk_collector_config_dp_symmetrics_conf:
  file.managed:
    - name: /data/logstash/conf.d/symmetrics.conf
    - source: salt://elk/collector/files/indices/symmetrics_collector.conf.jinja
    - user: {{ user }}
    - group: {{ group }}
    - mode: 0644
    - template: jinja
    - defaults:
        pubsub_topic: {{pubsub_topic}}
        perf_project_id: {{perf_project_id}}      
        env: {{ env }}
        influx_host: {{ influx_host}}
        influx_port: {{ influxdb_port}}
        influx_user: {{ influxdb_username}}
        influx_pass: {{ influxdb_password}}
    - listen_in:
        - service: logstash

elk_collector_config_dp_mongo_conf:
  file.managed:
    - name: /data/logstash/conf.d/mongo.conf
    - source: salt://elk/collector/files/indices/mongo_collector.conf.jinja
    - template: jinja
    - mode: 0644
    - user: {{ user }}
    - group: {{ group }}
    - defaults:
        env: {{ env }}
        elastic_cloud_url: {{ elastic_cloud_url }}
        template_dir: {{ template_dir }}
        splunk_hec_endpoint: {{ splunk_hec_endpoint }}
        splunk_hec_token_mongo: {{ splunk_hec_token_mongo }}
    - listen_in:
        - service: logstash

elk_collector_config_dp_hadoop_conf:
  file.managed:
    - name: /data/logstash/conf.d/hadoop.conf
    - source: salt://elk/collector/files/indices/hadoop_collector.conf.jinja
    - template: jinja
    - user: {{ user }}
    - group: {{ group }}
    - defaults:
        env: {{ env }}
        elastic_cloud_url: {{ elastic_cloud_url }}
        template_dir: {{ template_dir }}
        splunk_hec_endpoint: {{ splunk_hec_endpoint }}
        splunk_hec_token_hadoop: {{ splunk_hec_token_hadoop }}
    - mode: 0644
    - listen_in:
        - service: logstash

elk_collector_config_dp_hbase_conf:
  file.managed:
    - name: /data/logstash/conf.d/hbase.conf
    - source: salt://elk/collector/files/indices/hbase_collector.conf.jinja
    - template: jinja
    - user: {{ user }}
    - group: {{ group }}
    - defaults:
        env: {{ env }}
        elastic_cloud_url: {{ elastic_cloud_url }}
        template_dir: {{ template_dir }}
        splunk_hec_endpoint: {{ splunk_hec_endpoint }}
        splunk_hec_token_hbase: {{ splunk_hec_token_hbase }}
    - mode: 0644
    - listen_in:
        - service: logstash

elk_collector_config_dp_tomcat_conf:
  file.managed:
    - name: /data/logstash/conf.d/tomcat.conf
    - source: salt://elk/collector/files/indices/tomcat_collector.conf.jinja
    - template: jinja
    - user: {{ user }}
    - group: {{ group }}
    - defaults:
        env: {{ env }}
        elastic_cloud_url: {{ elastic_cloud_url }}
        template_dir: {{ template_dir }}
        splunk_hec_endpoint: {{ splunk_hec_endpoint }}
        splunk_hec_token_tomcat_livecurrent: {{ splunk_hec_token_tomcat_livecurrent }}
        splunk_hec_token_tomcat_catalina: {{ splunk_hec_token_tomcat_catalina }}
    - mode: 0644
    - listen_in:
        - service: logstash

elk_collector_config_dp_xpod_conf:
  file.managed:
    - name: /data/logstash/conf.d/xpod.conf
    - source: salt://elk/collector/files/indices/xpod_collector.conf.jinja
    - template: jinja
    - user: {{ user }}
    - group: {{ group }}
    - defaults:
        env: {{ env }}
        elastic_cloud_url: {{ elastic_cloud_url }}
        region_hash: {{ region_hash }}
        template_dir: {{ template_dir }}
        splunk_hec_endpoint: {{ splunk_hec_endpoint }}
        splunk_hec_token_xpod_livecurrent: {{ splunk_hec_token_xpod_livecurrent }}
    - mode: 0644
    - listen_in:
        - service: logstash

elk_collector_config_dp_nginx_conf:
  file.managed:
    - name: /data/logstash/conf.d/nginx.conf
    - source: salt://elk/collector/files/indices/nginx_collector.conf.jinja
    - template: jinja
    - user: {{ user }}
    - group: {{ group }}
    - defaults:
        env: {{ env }}
        elastic_cloud_url: {{ elastic_cloud_url }}
        region_hash: {{ region_hash }}
        template_dir: {{ template_dir }}
        splunk_hec_endpoint: {{ splunk_hec_endpoint }}
        splunk_hec_token_nginx_proxy_access: {{ splunk_hec_token_nginx_proxy_access }}
        splunk_hec_token_nginx_proxy_error: {{ splunk_hec_token_nginx_proxy_error }}
    - mode: 0644
    - listen_in:
        - service: logstash

elk_collector_config_dp_business_info_conf:
  file.managed:
    - name: /data/logstash/conf.d/business.conf
    - source: salt://elk/collector/files/indices/business_collector.conf.jinja
    - template: jinja
    - user: {{ user }}
    - group: {{ group }}
    - defaults:
        logstashv2_sqs_key: {{ logstashv2_sqs_key}}
        logstashv2_sqs_token: {{ logstashv2_sqs_token}}
        logstashv2_aws_user: {{ logstashv2_aws_user}}
        logstashv2_aws_url: {{ logstashv2_aws_url}}
        env: {{ env }}
        region: {{ aws_firehoses3_region }}
        aws_access_key: {{ aws_access_key }}
        aws_secret_key: {{ aws_secret_key }}
        pubsub_bi_topic: {{pubsub_bi_topic}}
        perf_project_id: {{perf_project_id}}
        stage_pubsub_bi_topic: {{stage_pubsub_bi_topic}}
        stage_perf_project_id: {{stage_perf_project_id}}
        aws_business_bucket: {{aws_business_bucket}}
        aws_corp_business_bucket: {{aws_corp_business_bucket}}
        logstash_business_queue: {{ logstashv2_business_queue }}
    - mode: 0644
    - listen_in:
        - service: logstash

elk_logstash_config_dp_system_conf:
  file.managed:
    - name: /data/logstash/conf.d/salt_node.conf
    - source: salt://elk/collector/files/indices/salt_collector.conf.jinja
    - template: jinja
    - user: {{ user }}
    - group: {{ group }}
    - mode: 0644
    - defaults:
        env: {{ env }}
        elastic_cloud_url: {{ elastic_cloud_url }}
        template_dir: {{ template_dir }}
    - mode: 0644
    - listen_in:
        - service: logstash

elk_logstash_config_dp_rtc_conf:
  file.managed:
    - name: /data/logstash/conf.d/rtc.conf
    - source: salt://elk/collector/files/indices/rtc_collector.conf.jinja
    - template: jinja
    - user: {{ user }}
    - group: {{ group }}
    - mode: 0644
    - mode: 0644
    - defaults:
        elastic_cloud_url: {{ elastic_cloud_url }}
        env: {{ env }}
        template_dir: {{ template_dir }}
    - listen_in:
        - service: logstash


elk_collector_config_dp_beats_conf:
  file.managed:
    - name: /data/logstash/conf.d/beats-ingest.conf
    - source: salt://elk/collector/files/indices/beats-ingest.jinja
    - user: {{ user }}
    - group: {{ group }}
    - mode: 0644
    - template: jinja
    - defaults:
        env: {{ env }}
    - listen_in:
        - service: logstash

/etc/telegraf/telegraf.d/log_pipeline.conf:
  file.managed:
    - source: salt://monitor/client/telegraf/templates/logstash_pipelines.jinja
    - makedirs: False
    - user: telegraf
    - group: telegraf
    - mode: 0644
    - template: jinja

/etc/telegraf/telegraf.conf:
  file.managed:
    - source: salt://elk/collector/files/telegraf.jinja
    - makedirs: False
    - user: telegraf
    - group: telegraf
    - mode: 0644
    - template: jinja

elk_collector_config_dp_service_running:
  service.running:
    - name: logstash
    - enable: False
    - full_restart: True
