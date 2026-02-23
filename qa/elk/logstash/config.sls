{% from 'common/env_vars.sls' import client_short,env,stype,sroles,os,hostname,domain,allinone,allinone_ha,pod_group,pod_short,pod_type,
                                     pod_name,pod_eid,pod_defaults,pod_instance, pod_logical_region, pod_region, pod_config,cloud_provider,public_pod %}
{% from 'elk/env_vars.sls' import elk_url, elk_hosts, logstash_queues %}

{% if 'logstash' in stype  %}

include:
  - security.perms.logstash


{% set allinone = salt['grains.get']('allinone', 'True') %}
{% set cluster_aha = salt['grains.get']('allinone_ha', 'True') %}

{% if cluster_aha %}
{% set shard_count = 3 %}
{% set replica_count = 1 %}
{% else %}
{% set shard_count = 1 %}
{% set relica = 0 %}
{% endif %}

{% set user = pillar['elk']['master']['logstash']['user'] %}
{% set group = pillar['elk']['master']['logstash']['group'] %}

{% set perf_project_id = salt['pillar.get']('performance_analytics:project_id', '') %}
{% set perf_project_id = salt['pillar.get'](pod_defaults + ':performance_analytics:project_id', perf_project_id ) %}

{% set aws_access_key = pillar['pod_defaults']['kinesis_datapipline_producer_access_key'] %}
{% set aws_secret_key = pillar['pod_defaults']['kinesis_datapipline_producer_secret_key'] %}
{% set elastic_cloud_url = salt['pillar.get'](pod_defaults + ':elastic_cloud_url') %}
{% set logstashv2_sqs_key = salt['pillar.get'](pod_defaults + ':logstashv2_sqs_key') %}
{% set logstashv2_sqs_token = salt['pillar.get'](pod_defaults + ':logstashv2_sqs_token') %}
{% set logstashv2_aws_user = salt['pillar.get'](pod_defaults + ':logstashv2_aws_user') %}
{% set logstashv2_aws_url  = salt['pillar.get'](pod_defaults + ':logstashv2_aws_url') %}
{% set logstashv2_mongo_queue  = salt['pillar.get'](pod_defaults + ':logstashv2_mongo_queue') %}
{% set logstashv2_tomcat_queue  = salt['pillar.get'](pod_defaults + ':logstashv2_tomcat_queue') %}
{% set logstashv2_hbase_queue  = salt['pillar.get'](pod_defaults + ':logstashv2_hbase_queue') %}
{% set logstashv2_hadoop_queue  = salt['pillar.get'](pod_defaults + ':logstashv2_hadoop_queue') %}
{% set logstashv2_nginx_queue  = salt['pillar.get'](pod_defaults + ':logstashv2_nginx_queue') %}
{% set logstashv2_business_queue  = salt['pillar.get'](pod_defaults + ':logstashv2_business_queue') %}
{% set logstashv2_xpod_queue  = salt['pillar.get'](pod_defaults + ':logstashv2_xpod_queue') %}
{% set logstashv2_symmsg_queue  = salt['pillar.get'](pod_defaults + ':logstashv2_symmsg_queue') %}
{% set logstashv2_system_queue  = salt['pillar.get'](pod_defaults + ':logstashv2_system_queue') %}
{% set logstashv2_queue  = salt['pillar.get'](pod_defaults + ':logstashv2_queue') %}
{% set stage_pubsub_bi_topic = salt['pillar.get']('stage_performance_analytics:stage_pubsub_bi_topic', 'bi_events_dev') %}
{% set stage_pubsub_bi_topic = salt['pillar.get'](pod_defaults + ':stage_performance_analytics:stage_pubsub_bi_topic', stage_pubsub_bi_topic ) %}
{% set stage_perf_project_id = salt['pillar.get']('stage_performance_analytics:stage_project_id', '') %}
{% set stage_perf_project_id = salt['pillar.get'](pod_defaults + ':stage_performance_analytics:stage_project_id', stage_perf_project_id ) %}
{% set stage_pubsub_topic = salt['pillar.get']('stage_performance_analytics:stage_pubsub_topic', 'global_logs_dev') %}
{% set stage_pubsub_topic = salt['pillar.get'](pod_defaults + ':stage_performance_analytics:stage_pubsub_topic', stage_pubsub_topic ) %}
{% set stage_pubsub_msg_trace_topic = salt['pillar.get']('stage_performance_analytics:stage_pubsub_msg_trace_topic', 'global_msg_trace_dev') %}
{% set stage_pubsub_msg_trace_topic = salt['pillar.get'](pod_defaults + ':stage_performance_analytics:stage_pubsub_msg_trace_topic', stage_pubsub_msg_trace_topic ) %}
{% set stage_pubsub_topic_audit = salt['pillar.get']('stage_performance_analytics:stage_pubsub_topic_audit', 'global-audit-logs') %}
{% set stage_pubsub_topic_audit = salt['pillar.get'](pod_defaults + ':stage_performance_analytics:stage_pubsub_topic_audit', stage_pubsub_topic_audit ) %}


{% set pubsub_bi_topic = salt['pillar.get']('performance_analytics:pubsub_bi_topic', 'bi_events_dev') %}
{% set pubsub_bi_topic = salt['pillar.get'](pod_defaults + ':performance_analytics:pubsub_bi_topic', pubsub_bi_topic ) %}
{% set pubsub_topic = salt['pillar.get']('performance_analytics:pubsub_topic', 'global_logs_dev') %}
{% set pubsub_topic = salt['pillar.get'](pod_defaults + ':performance_analytics:pubsub_topic', pubsub_topic ) %}
{% set pubsub_msg_trace_topic = salt['pillar.get']('performance_analytics:pubsub_msg_trace_topic', 'global_msg_trace_dev') %}
{% set pubsub_msg_trace_topic = salt['pillar.get'](pod_defaults + ':performance_analytics:pubsub_msg_trace_topic', pubsub_msg_trace_topic ) %}
{% set pubsub_topic_audit = salt['pillar.get']('performance_analytics:pubsub_topic_audit', 'global-audit-logs') %}
{% set pubsub_topic_audit = salt['pillar.get'](pod_defaults + ':performance_analytics:pubsub_topic_audit', pubsub_topic_audit ) %}

{% set ls_sensu_api = salt['pillar.get'](pod_config + ':ls_sensu_api') %}
{% if ls_sensu_api is not defined or ls_sensu_api == '' %}
{% set ls_sensu_api = salt['pillar.get'](pod_defaults + ':ls_sensu_api') %}
{% endif %}

{% set use_vault = salt['pillar.get'](pod_defaults + ':vault:enable:elk', False) %}

{% set wenger_dir = '/data/utils' %}
{% set wenger_log_dir = wenger_dir + '/logs' %}

{% set ls_heap_size = salt['pillar.get'](pod_name + ':max_heap_size:logstash', '2048') + 'm' %}

{% set logstash_systemd_memory_limit = salt['pillar.get'](pod_defaults + ':logstash_systemd_memory_limit', '2560M') %}
{% set logstash_systemd_memory_limit = salt['pillar.get'](pod_config + ':logstash_systemd_memory_limit', logstash_systemd_memory_limit) %}

{% set cloud_log_version = salt['cmd.run']('rpm -q  --queryformat "%{VERSION}-%{RELEASE}-%{ARCH}\n" cloud-log-harvester') %}
{% if cloud_log_version == "package cloud-log-harvester is not installed" %}
  {% set cloud_log_version = None %}
{% endif %}



elk_logstash_config_systemd_logstash:
  file.directory:
    - name: /etc/systemd/system/logstash.service.d
    - user: root
    - group: root
    - makedirs: True

elk_logstash_config_systemd_overrides:
  file.managed:
    - name: /etc/systemd/system/logstash.service.d/overrides.conf
    - source: salt://elk/logstash/files/logstash_systemd_overrides.conf
    - user: root
    - group: root
    - mode: 0660
    - template: jinja
    - defaults:
        logstash_systemd_memory_limit: {{ logstash_systemd_memory_limit }}
    - listen_in:
        - service: logstash

elk_logstash_config_dp_perms_opt_logstash:
  file.directory:
    - name: /opt/logstash
    - user: {{ user }}
    - group: {{ group }}
    - makedirs: True
    - recurse:
      - user
      - group

elk_logstash_config_dp_perms_data_logstash:
  file.directory:
    - name: /data/logstash
    - user: {{ user }}
    - group: {{ group }}
    - makedirs: True
    - recurse:
      - user
      - group

{% if use_vault %}

logstash_certs_dir:
  file.directory:
    - name: /data/logstash/certs
    - user: {{ user }}
    - group: {{ group }}
    - dir_mode: 750
    - file_mode: 640

logstash_forwarder_crt:
  vault_file.managed:
    - name: /data/logstash/certs/logstash-forwarder.crt
    - vault_path: {{ salt['certs_vault.get_cert_vault_path']('logstash-forwarder.crt') }}
    - vault_key: cert
    - user: {{ user }}
    - group: {{ group }}
    - mode: 640
    - show_diff: False

logstash_forwarder_key:
  vault_file.managed:
    - name: /data/logstash/certs/logstash-forwarder.key
    - vault_path: {{ salt['certs_vault.get_cert_vault_path']('logstash-forwarder.key') }}
    - vault_key: key
    - user: {{ user }}
    - group: {{ group }}
    - mode: 640
    - show_diff: False

{% else %}

elk_logstash_config_dp_certs:
  file.recurse:
    - name: /data/logstash/certs
    - source: salt://_a_binaries/certs/elk
    - user: {{ user }}
    - group: {{ group }}
    - dir_mode: 0755
    - file_mode: 0440
    - include_empty: True
    - listen_in:
        - service: logstash

{% endif %}

elk_logstash_config_dp_properties:
  file.managed:
    - name: /etc/default/logstash
    - source: salt://elk/logstash/files/logstash.properties
    - user: {{ user }}
    - group: {{ group }}
    - mode: 0644
    - template: jinja
    - defaults:
        ls_heap_size: {{ ls_heap_size }}
    - listen_in:
        - service: logstash


elk_logstash_config_dp_logstash_yml:
  file.managed:
    - name: /data/logstash/logstash.yml
    - source: salt://elk/logstash/files/logstash.yml
    - user: {{ user }}
    - group: {{ group }}
    - mode: 0644
    - template: jinja
    - listen_in:
        - service: logstash

elk_logstash_config_dp_pipeline:
  file.managed:
    - name: /data/logstash/pipelines.yml
    - source: salt://elk/logstash/files/pipelines.yml
    - user: {{ user }}
    - group: {{ group }}
    - mode: 0644
    - template: jinja
    - listen_in:
        - service: logstash


elk_logstash_config_dp_nginx_patterns:
  file.managed:
    - name: /data/logstash/patterns/nginx
    - source: salt://nginx/files/nginx.patterns
    - user: {{ user }}
    - group: {{ group }}
    - mode: 0644
    - listen_in:
        - service: logstash
    - require:
        - file: elk_logstash_config_dp_patterns_dir


elk_logstash_config_dp_salt_patterns:
  file.managed:
    - name: /data/logstash/patterns/salt
    - source: salt://elk/logstash/files/indices/salt.patterns
    - user: {{ user }}
    - group: {{ group }}
    - mode: 0644
    - listen_in:
        - service: logstash
    - require:
        - file: elk_logstash_config_dp_patterns_dir

elk_logstash_config_dp_secure_patterns:
  file.managed:
    - name: /data/logstash/patterns/sys-secure
    - source: salt://elk/logstash/files/indices/sys-secure.patterns
    - user: {{ user }}
    - group: {{ group }}
    - mode: 0644
    - listen_in:
        - service: logstash
    - require:
        - file: elk_logstash_config_dp_patterns_dir


elk_logstash_config_dp_hbase_patterns:
  file.managed:
    - name: /data/logstash/patterns/hbase
    - source: salt://elk/logstash/files/indices/hbase.patterns
    - user: {{ user }}
    - group: {{ group }}
    - mode: 0644
    - listen_in:
        - service: logstash
    - require:
        - file: elk_logstash_config_dp_patterns_dir

elk_logstash_config_dp_catalina_patterns:
  file.managed:
    - name: /data/logstash/patterns/catalina
    - source: salt://elk/logstash/files/indices/catalina.patterns
    - user: {{ user }}
    - group: {{ group }}
    - mode: 0644
    - listen_in:
        - service: logstash
    - require:
        - file: elk_logstash_config_dp_patterns_dir

elk_logstash_config_dp_conf_dir:
  file.directory:
    - name: /data/logstash/conf.d
    - mode: 755
    - user: {{ user }}
    - group: {{ group }}

elk_logstash_config_dp_log_dir:
  file.directory:
    - name: /data/logstash/log
    - mode: 755
    - user: {{ user }}
    - group: {{ group }}

elk_logstash_config_dp_patterns_dir:
  file.directory:
    - name: /data/logstash/patterns
    - mode: 755
    - user: {{ user }}
    - group: {{ group }}

elk_logstash_config_dp_sincedbs_dir:
  file.directory:
    - name: /data/logstash/sincedbs
    - mode: 755
    - user: {{ user }}
    - group: {{ group }}
    - recurse:
      - user
      - group

elk_logstash_config_dp_templates_dir:
  file.directory:
    - name: /data/logstash/es_templates
    - mode: 755
    - user: {{ user }}
    - group: {{ group }}
    - recurse:
      - user
      - group

elk_logstash_remove_logstash_conf:
  file.absent:
    - name: /data/logstash/conf.d/logstash.conf


elk_logstash_config_dp_conf:
  file.managed:
    - name: /data/logstash/conf.d/000_applications.conf
    - source: salt://elk/logstash/files/indices/applications.conf.jinja
    - user: {{ user }}
    - group: {{ group }}
    - mode: 0644
    - template: jinja
    - defaults:
        livecurrent_log: /data/tomcat/logs/livecurrent.log
        symphony_log: {{ wenger_log_dir }}/symphony.log
        xpod_log: /data/xpod/symphony.log
        xpod_audit_log: /data/xpod/audit.log
        elk_hosts: {{ elk_hosts }}
        logstash_forwarder_cert: /data/logstash/certs/logstash-forwarder.crt
        logstash_forwarder_key:  /data/logstash/certs/logstash-forwarder.key
        allinone: {{ allinone }}
        pod_name: {{ pod_name }}
        pod_eid: {{ pod_eid }}
        elastic_cloud_url: {{ elastic_cloud_url }}
        logstash_queue: {{ logstashv2_queue }}
        logstash_xpod_queue: {{ logstashv2_xpod_queue }}
        logstash_mongo_queue: {{ logstashv2_mongo_queue }}
        logstashv2_sqs_key: {{ logstashv2_sqs_key }}
        logstashv2_sqs_token: {{ logstashv2_sqs_token }}
        logstashv2_aws_user: {{ logstashv2_aws_user }}
        logstashv2_aws_url: {{ logstashv2_aws_url }}
    - listen_in:
        - service: logstash

elk_logstash_config_dp_hadoop_remove_conf:
  file.absent:
    - name: /data/logstash/conf.d/hadoop.conf

elk_logstash_config_dp_hadoop_conf:
  file.managed:
    - name: /data/logstash/conf.d/012_hadoop.conf
    - source: salt://elk/logstash/files/indices/hadoop_logstash.conf
    - template: jinja
    - user: {{ user }}
    - group: {{ group }}
    - defaults:
        logstashv2_sqs_key: {{ logstashv2_sqs_key}}
        logstashv2_sqs_token: {{ logstashv2_sqs_token}}
        logstashv2_aws_user: {{ logstashv2_aws_user}}
        logstashv2_aws_url: {{ logstashv2_aws_url}}
        elastic_cloud_url: {{ elastic_cloud_url }}
        logstash_hadoop_queue: {{ logstashv2_hadoop_queue }}
        logstash_hbase_queue: {{ logstashv2_hbase_queue }}
        pod_name: {{ pod_name }}
        pod_eid: {{ pod_eid }}
    - mode: 0644
    - listen_in:
        - service: logstash

elk_logstash_config_gce_rss:
  file.managed:
    - name: /data/logstash/es_templates/perf-gce.json
    - source: salt://elk/collector/files/perf-gce.json.jinja
    - template: jinja
    - mode: 0644
    - show_changes: False

elk_logstash_config_dp_symmsg_conf:
  file.managed:
    - name: /data/logstash/conf.d/014_sym_messaging.conf
    - source: salt://elk/logstash/files/indices/sym_messaging_logstash.conf
    - template: jinja
    - user: {{ user }}
    - group: {{ group }}
    - defaults:
        logstashv2_sqs_key: {{ logstashv2_sqs_key}}
        logstashv2_sqs_token: {{ logstashv2_sqs_token}}
        logstashv2_aws_user: {{ logstashv2_aws_user}}
        logstashv2_aws_url: {{ logstashv2_aws_url}}
        logstash_symmsg_queue: {{ logstashv2_symmsg_queue }}
        pod_name: {{ pod_name }}
        cloud_log_version: {{cloud_log_version}}
        pod_eid: {{ pod_eid }}
        cloud_provider: {{ cloud_provider }}
        pubsub_msg_trace_topic: {{pubsub_msg_trace_topic}}
        pubsub_topic: {{pubsub_topic}}
        perf_project_id: {{perf_project_id}}
    - mode: 0644
    - listen_in:
        - service: logstash

elk_logstash_config_dp_audit_rec_conf:
  file.managed:
    - name: /data/logstash/conf.d/000_audit_rec.conf
    - source: salt://elk/logstash/files/indices/audit-rec.conf.jinja
    - user: {{ user }}
    - group: {{ group }}
    - mode: 0644
    - template: jinja
    - defaults:
        elk_hosts: {{ elk_hosts }}
        logstash_forwarder_cert: /data/logstash/certs/logstash-forwarder.crt
        logstash_forwarder_key:  /data/logstash/certs/logstash-forwarder.key
        allinone: {{ allinone }}
        pod_name: {{ pod_name }}
        pod_eid: {{ pod_eid }}
        env: {{ env }}
        xpod_audit_log: /data/xpod/audit.log
        elastic_cloud_url: {{ elastic_cloud_url }}
        logstashv2_sqs_key: {{ logstashv2_sqs_key }}
        logstash_queue: {{ logstashv2_queue }}
        logstashv2_sqs_token: {{ logstashv2_sqs_token }}
        logstashv2_aws_user: {{ logstashv2_aws_user }}
        logstashv2_aws_url: {{ logstashv2_aws_url }}
    - listen_in:
        - service: logstash

elk_logstash_config_dp_audit_conf:
  file.managed:
    - name: /data/logstash/conf.d/000_audit.conf
    - source: salt://elk/logstash/files/indices/audit.conf.jinja
    - user: {{ user }}
    - group: {{ group }}
    - mode: 0644
    - template: jinja
    - defaults:
        elk_hosts: {{ elk_hosts }}
        logstash_forwarder_cert: /data/logstash/certs/logstash-forwarder.crt
        logstash_forwarder_key:  /data/logstash/certs/logstash-forwarder.key
        allinone: {{ allinone }}
        pod_name: {{ pod_name }}
        pod_eid: {{ pod_eid }}
        env: {{ env }}
        xpod_audit_log: /data/xpod/audit.log
        elastic_cloud_url: {{ elastic_cloud_url }}
        logstashv2_sqs_key: {{ logstashv2_sqs_key }}
        logstash_queue: {{ logstashv2_queue }}
        logstashv2_sqs_token: {{ logstashv2_sqs_token }}
        logstashv2_aws_user: {{ logstashv2_aws_user }}
        logstashv2_aws_url: {{ logstashv2_aws_url }}
    - listen_in:
        - service: logstash

elk_logstash_config_dp_remove_self_conf:
  file.absent:
    - name: /data/logstash/conf.d/self.conf

elk_logstash_config_dp_self_conf:
  file.managed:
    - name: /data/logstash/conf.d/000_self.conf
    - source: salt://elk/logstash/files/indices/self_logstash.conf.jinja
    - mode: 0644
    - template: jinja
    - user: {{ user }}
    - group: {{ group }}
    - defaults:
        elk_hosts: {{ elk_hosts }}
        pod_name: {{ pod_name }}
        pod_eid: {{ pod_eid }}
        elastic_cloud_url: {{ elastic_cloud_url }}
        logstashv2_sqs_key: {{ logstashv2_sqs_key }}
        logstashv2_sqs_token: {{ logstashv2_sqs_token }}
        logstashv2_aws_user: {{ logstashv2_aws_user }}
        logstashv2_aws_url: {{ logstashv2_aws_url }}
        logstash_queue: {{ logstashv2_queue }}
    - listen_in:
        - service: logstash

elk_logstash_config_dp_remove_symphony_conf:
  file.absent:
    - name: /data/logstash/conf.d/000_symphony.conf

elk_logstash_config_dp_symphony_conf:
  file.managed:
    - name: /data/logstash/conf.d/000_symphony.conf
    - source: salt://elk/logstash/files/indices/symphony_logstash.conf.jinja
    - mode: 0644
    - template: jinja
    - user: {{ user }}
    - group: {{ group }}
    - defaults:
        symphony_client_logs_log: /data/tomcat/logs/symphony-client-logs.log
        symphony_onprem_log: /data/tomcat/logs/symphony-onprem.log
        symphony_cecl_server_log: /data/tomcat/logs/symphony-cecl-server.log
        elk_hosts: {{ elk_hosts }}
        pod_name: {{ pod_name }}
        env: {{ env }}
        hostname: {{ hostname }}
        pod_eid: {{ pod_eid }}
        pod_group: {{ pod_group }}
        pod_short: {{pod_short }}
        pod_type: {{ pod_type }}
        int_count: {{ pod_instance }}
        logical_region: {{ pod_logical_region }}
        logstash_symmsg_queue: {{ logstashv2_symmsg_queue }}
        cloud_provider: {{ cloud_provider }}
        elastic_cloud_url: {{ elastic_cloud_url }}
        logstashv2_sqs_key: {{ logstashv2_sqs_key }}
        logstashv2_sqs_token: {{ logstashv2_sqs_token }}
        logstash_queue: {{ logstashv2_queue }}
        pubsub_msg_trace_topic: {{pubsub_msg_trace_topic}}
        pubsub_topic: {{pubsub_topic}}
        perf_project_id: {{perf_project_id}}
        logstash_tomcat_queue: {{ logstashv2_tomcat_queue }}
        logstashv2_aws_user: {{ logstashv2_aws_user }}
        logstashv2_aws_url: {{ logstashv2_aws_url }}
    - listen_in:
        - service: logstash

elk_logstash_config_dp_remove_tomcat_conf:
  file.absent:
    - name: /data/logstash/conf.d/tomcat.conf

elk_logstash_config_dp_tomcat_conf:
  file.managed:
    - name: /data/logstash/conf.d/000_tomcat.conf
    - source: salt://elk/logstash/files/indices/tomcat_logstash.conf
    - template: jinja
    - mode: 0644
    - user: {{ user }}
    - group: {{ group }}
    - defaults:
        elk_hosts: {{ elk_hosts }}
        pod_name: {{ pod_name }}
        pod_eid: {{ pod_eid }}
        elastic_cloud_url: {{ elastic_cloud_url }}
        logstashv2_sqs_key: {{ logstashv2_sqs_key }}
        logstashv2_sqs_token: {{ logstashv2_sqs_token }}
        logstashv2_aws_user: {{ logstashv2_aws_user }}
        logstash_queue: {{ logstashv2_queue }}
        logstash_tomcat_queue: {{ logstashv2_tomcat_queue }}
        logstashv2_aws_url: {{ logstashv2_aws_url }}
    - listen_in:
        - service: logstash


elk_logstash_config_dp_hbase_conf:
  file.absent:
    - name: /data/logstash/conf.d/hbase.conf

elk_logstash_config_dp_remove_nginx_conf:
  file.absent:
    - name: /data/logstash/conf.d/nginx.conf

elk_logstash_config_dp_nginx_conf:
  file.managed:
    - name: /data/logstash/conf.d/000_nginx.conf
    - source: salt://elk/logstash/files/indices/nginx_logstash.conf
    - template: jinja
    - user: {{ user }}
    - group: {{ group }}
    - defaults:
        elk_hosts: {{ elk_hosts }}
        pod_name: {{ pod_name }}
        pod_eid: {{ pod_eid }}
        env: {{ env }}
        cloud_provider: {{cloud_provider}}
        pubsub_topic: {{pubsub_topic}}
        perf_project_id: {{perf_project_id}}
        elastic_cloud_url: {{ elastic_cloud_url }}
        logstashv2_sqs_key: {{ logstashv2_sqs_key }}
        logstash_symmsg_queue: {{ logstashv2_symmsg_queue }}
        logstashv2_sqs_token: {{ logstashv2_sqs_token }}
        logstashv2_aws_user: {{ logstashv2_aws_user }}
        logstash_nginx_queue: {{ logstashv2_nginx_queue }}
        logstashv2_aws_url: {{ logstashv2_aws_url }}
    - mode: 0644
    - listen_in:
        - service: logstash

elk_logstash_config_dp_httppost_sh:
  file.managed:
    - name: /opt/logstash/bin/httppost.sh
    - source: salt://elk/logstash/files/indices/httppost.sh.jinja
    - template: jinja
    - defaults:
        ls_sensu_api: {{ ls_sensu_api }}
    - user: {{ user }}
    - group: {{ group }}
    - mode: 0750

elk_logstash_config_dp_remove_integration_bridge_conf:
  file.absent:
    - name: /data/logstash/conf.d/integration_bridge.conf

elk_logstash_config_dp_integration_bridge_conf:
  file.managed:
    - name: /data/logstash/conf.d/000_integration_bridge.conf
    - source: salt://elk/logstash/files/indices/integration_bridge_logstash.conf
    - template: jinja
    - user: {{ user }}
    - group: {{ group }}
    - defaults:
        elk_hosts: {{ elk_hosts }}
        pod_name: {{ pod_name }}
        pod_eid: {{ pod_eid }}
        elastic_cloud_url: {{ elastic_cloud_url }}
        logstashv2_sqs_key: {{ logstashv2_sqs_key }}
        logstashv2_sqs_token: {{ logstashv2_sqs_token }}
        logstashv2_aws_user: {{ logstashv2_aws_user }}
        logstashv2_aws_url: {{ logstashv2_aws_url }}
        logstash_queue: {{ logstashv2_queue }}
    - mode: 0644
    - listen_in:
        - service: logstash

{% if env == 'stage' %}
elk_collector_config_gcestage_rss:
  file.managed:
    - name: /data/logstash/es_templates/perf-gce-stage.json
    - source: salt://elk/collector/files/perf-gce-stage.json.jinja
    - template: jinja
    - mode: 0644
    - show_changes: False

{% endif %}


elk_collector_config_gce_rss:
  file.managed:
    - name: /data/logstash/es_templates/perf-gce.json
    - source: salt://elk/collector/files/perf-gce.json.jinja
    - template: jinja
    - mode: 0644
    - show_changes: False


elk_logstash_config_dp_remove_999_output_kinesis_conf:
    file.absent:
        - name: /data/logstash/conf.d/999_output_kinesis.conf

elk_logstash_config_dp_001_filter_metrics_conf:
    file.absent:
        - name: /data/logstash/conf.d/001_filter_metrics.conf

elk_logstash_config_dp_002_input_jmx_conf:
  file.absent:
    - name: /data/logstash/conf.d/002_input_jmx.conf

elk_logstash_config_dp_remove_jmx_conf_dir:
    file.absent:
       - name: /data/logstash/conf.d/jmx_conf

elk_logstash_config_dp_003_input_metricbeat_conf:
    file.absent:
        - name: /data/logstash/conf.d/003_input_metricbeat.conf

elk_logstash_config_dp_004_input_tomcat_conf:
    file.absent:
        - name: /data/logstash/conf.d/004_input_tomcat.conf

elk_logstash_config_dp_005_input_sbe_logs_conf:
    file.absent:
        - name: /data/logstash/conf.d/005_input_sbe_logs.conf

elk_logstash_config_dp_006_input_symphony_client_events_conf:
  file.managed:
    - name: /data/logstash/conf.d/006_input_symphony_client_events.conf
    - source: salt://elk/logstash/files/indices/006_input_symphony_client_events.jinja
    - mode: 0644
    - template: jinja
    - user: {{ user }}
    - group: {{ group }}
    - defaults:
        pod_name: {{ pod_name }}
        env: {{ env }}
        pod_eid: {{ pod_eid }}
        pod_type: {{ pod_type }}
        pod_group: {{ pod_group }}
        pod_short: {{pod_short }}
        int_count: {{ pod_instance }}
        logical_region: {{ pod_logical_region }}
        elastic_cloud_url: {{ elastic_cloud_url }}
        elk_hosts: {{ elk_hosts }}
        perf_project_id: {{ perf_project_id }}
        pubsub_bi_topic: {{ pubsub_bi_topic }}
        stage_perf_project_id : {{stage_perf_project_id}}
        stage_pubsub_bi_topic : {{stage_pubsub_bi_topic}}
        logstashv2_sqs_key: {{ logstashv2_sqs_key }}
        logstashv2_sqs_token: {{ logstashv2_sqs_token }}
        logstashv2_aws_user: {{ logstashv2_aws_user }}
        logstashv2_aws_url: {{ logstashv2_aws_url }}
        logstash_business_queue: {{ logstashv2_business_queue }}
    - mode: 0644
    - listen_in:
        - service: logstash

elk_logstash_config_dp_input_directory_conf:
    file.absent:
        - name: /data/logstash/conf.d/007_input_directory.conf

elk_logstash_config_dp_007_input_directory_conf:
  file.managed:
    - name: /data/logstash/conf.d/007_input_directory.conf
    - source: salt://elk/logstash/files/indices/markit-directory.conf.jinja
    - mode: 0644
    - template: jinja
    - user: {{ user }}
    - group: {{ group }}
    - defaults:
        pod_name: {{ pod_name }}
        pod_eid: {{ pod_eid }}
        elastic_cloud_url: {{ elastic_cloud_url }}
        elk_hosts: {{ elk_hosts }}
        logstashv2_sqs_key: {{ logstashv2_sqs_key }}
        logstashv2_sqs_token: {{ logstashv2_sqs_token }}
        logstashv2_aws_user: {{ logstashv2_aws_user }}
        logstashv2_aws_url: {{ logstashv2_aws_url }}
        logstash_queue: {{ logstashv2_queue }}
    - mode: 0644
    - listen_in:
        - service: logstash

elk_logstash_config_dp_008_input_kafka_conf:
    file.absent:
        - name: /data/logstash/conf.d/008_input_kafka.conf

elk_logstash_config_dp_009_input_mongo_conf:
    file.absent:
        - name: /data/logstash/conf.d/009_input_mongo.conf

elk_logstash_config_dp_010_input_zookeeper_conf:
    file.absent:
        - name: /data/logstash/conf.d/010_input_zookeeper.conf

elk_logstash_config_dp_011_input_solr_conf:
    file.absent:
        - name: /data/logstash/conf.d/011_input_solr.conf

elk_logstash_config_dp_012_input_hadoop_conf:
    file.managed:
        - name: /data/logstash/conf.d/012_input_hadoop.conf
        - replace: False

elk_logstash_config_dp_013_input_hbase_conf:
    file.managed:
        - name: /data/logstash/conf.d/013_input_hbase.conf
        - replace: False

elk_logstash_config_dp_014_input_nginx_conf:
    file.absent:
        - name: /data/logstash/conf.d/014_input_nginx.conf

elk_logstash_config_dp_015_input_generated_conf:
    file.absent:
        - name: /data/logstash/conf.d/015_input_generated.conf
#-------------------------------------------------------
# directory-rapi
#-------------------------------------------------------
{% if 'directory-elk' in sroles  %}
elk_logstash_config_ens_pipeline:
  file.managed:
    - name: /data/logstash/pipelines.yml
    - source: salt://elk/logstash/files/pipelines-enselk.yml
    - user: {{ user }}
    - group: {{ group }}
    - mode: 0644
    - template: jinja
    - listen_in:
        - service: logstash

elk_logstash_config_dp_ens_elk_conf:
  file.managed:
    - name: /data/logstash/conf.d/markit-directory.conf
    - source: salt://elk/logstash/files/indices/markit-directory.conf.jinja
    - template: jinja
    - user: {{ user }}
    - group: {{ group }}
    - defaults:
        pod_name: {{ pod_name }}
        pod_eid: {{ pod_eid }}
        elastic_cloud_url: {{ elastic_cloud_url }}
        logstashv2_sqs_key: {{ logstashv2_sqs_key }}
        logstashv2_sqs_token: {{ logstashv2_sqs_token }}
        logstashv2_aws_user: {{ logstashv2_aws_user }}
        logstashv2_aws_url: {{ logstashv2_aws_url }}
        logstash_queue: {{ logstashv2_queue }}
    - mode: 0644
    - listen_in:
        - service: logstash

elk_logstash_config_dp_013_input_audit_conf:
    file.absent:
        - name: /data/logstash/conf.d/000_audit.conf

elk_logstash_config_dp_014_input_ngx_conf:
    file.absent:
        - name: /data/logstash/conf.d/000_nginx.conf

{% endif %}

elk_logstash_secure_sys_readable:
  acl.present:
    - name: /var/log/secure
    - acl_type: user
    - acl_name: logstash
    - perms: r

elk_logstash_audit_sys_readable:
  acl.present:
    - name: /var/log/audit/audit.log
    - acl_type: user
    - acl_name: logstash
    - perms: r

elk_logstash_salt_sys_readable:
  acl.present:
    - name: /var/log/salt/minion
    - acl_type: user
    - acl_name: logstash
    - perms: r

elk_logstash_config_dp_020_system_conf:
  file.managed:
    - name: /data/logstash/conf.d/020_salt_node.conf
    - source: salt://elk/logstash/files/indices/salt_node_logstash.conf
    - template: jinja
    - user: {{ user }}
    - group: {{ group }}
    - mode: 0644
    - defaults:
        pod_name: {{ pod_name }}
        logstash_system_queue: {{ logstashv2_system_queue }}
        logstashv2_sqs_key: {{ logstashv2_sqs_key }}
        logstashv2_sqs_token: {{ logstashv2_sqs_token }}
        logstashv2_aws_user: {{ logstashv2_aws_user }}
        logstashv2_aws_url: {{ logstashv2_aws_url }}
    - mode: 0644
    - listen_in:
        - service: logstash

elk_logstash_config_dp_020_system_secure_conf:
  file.managed:
    - name: /data/logstash/conf.d/020_secure_node.conf
    - source: salt://elk/logstash/files/indices/sys_secure_logstash.conf
    - template: jinja
    - user: {{ user }}
    - group: {{ group }}
    - mode: 0644
    - defaults:
        pod_name: {{ pod_name }}
        logstash_system_queue: {{ logstashv2_system_queue }}
        logstashv2_sqs_key: {{ logstashv2_sqs_key }}
        logstashv2_sqs_token: {{ logstashv2_sqs_token }}
        logstashv2_aws_user: {{ logstashv2_aws_user }}
        logstashv2_aws_url: {{ logstashv2_aws_url }}
    - mode: 0644
    - listen_in:
        - service: logstash

elk_logstash_config_dp_service_running:
  service.running:
    - name: logstash
    - enable: False
    - full_restart: True

{% endif %}
