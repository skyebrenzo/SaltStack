{% from 'common/env_vars.sls' import client_short,env,stype,os,hostname,domain,allinone,allinone_ha,
                                     pod_name,pod_eid,pod_defaults,pod_config,zk_quorum,public_pod %}
{% from 'elk/env_vars.sls' import elk_url, elk_hosts %}

include:
  - security.perms.logstash

{% set allinone = salt['grains.get']('allinone', 'True') %}

{% set user = pillar['elk']['master']['logstash']['user'] %}
{% set group = pillar['elk']['master']['logstash']['group'] %}


{% set aws_firehose_region = 'us-east-1' %}

{% set aws_access_key = pillar['pod_defaults']['kinesis_datapipline_producer_access_key'] %}
{% set aws_secret_key = pillar['pod_defaults']['kinesis_datapipline_producer_secret_key'] %}


{% set ls_sensu_api = salt['pillar.get'](pod_config + ':ls_sensu_api') %}
{% if ls_sensu_api is not defined or ls_sensu_api == '' %}
{% set ls_sensu_api = salt['pillar.get'](pod_defaults + ':ls_sensu_api') %}
{% endif %}

{% set wenger_dir = '/data/utils' %}
{% set wenger_log_dir = wenger_dir + '/logs' %}

{% set ls_heap_size = salt['pillar.get'](pod_name + ':max_heap_size:logstash', '512') + 'm' %}


elk_logstash_local_config_dp_perms_opt_logstash:
  file.directory:
    - name: /opt/logstash
    - user: {{ user }}
    - group: {{ group }}
    - makedirs: True
    - recurse:
      - user
      - group

elk_logstash_local_config_dp_perms_data_logstash:
  file.directory:
    - name: /data/logstash
    - user: {{ user }}
    - group: {{ group }}
    - makedirs: True
    - recurse:
      - user
      - group


elk_logstash_local_config_dp_nginx_patterns:
  file.managed:
    - name: /data/logstash/patterns/nginx
    - source: salt://nginx/files/nginx.patterns
    - user: {{ user }}
    - group: {{ group }}
    - mode: 0644
    - listen_in:
        - service: logstash
    - require:
        - file: elk_logstash_local_config_dp_patterns_dir


elk_logstash_local_config_dp_catalina_patterns:
  file.managed:
    - name: /data/logstash/patterns/catalina
    - source: salt://elk/files/catalina.patterns
    - user: {{ user }}
    - group: {{ group }}
    - mode: 0644
    - listen_in:
        - service: logstash
    - require:
        - file: elk_logstash_local_config_dp_patterns_dir

elk_logstash_local_config_dp_conf_dir:
  file.directory:
    - name: /data/logstash/conf.d
    - mode: 755
    - user: {{ user }}
    - group: {{ group }}
    - clean: true

elk_logstash_local_config_dp_log_dir:
  file.directory:
    - name: /data/logstash/log
    - mode: 755
    - user: {{ user }}
    - group: {{ group }}

elk_logstash_local_config_dp_patterns_dir:
  file.directory:
    - name: /data/logstash/patterns
    - mode: 755
    - user: {{ user }}
    - group: {{ group }}

elk_logstash_local_config_dp_sincedbs_dir:
  file.directory:
    - name: /data/logstash/sincedbs
    - mode: 755
    - user: {{ user }}
    - group: {{ group }}
    - recurse:
      - user
      - group

elk_logstash_local_remove_logstash_conf:
  file.absent:
    - name: /data/logstash/conf.d/logstash.conf

elk_logstash_local_config_dp_conf:
  file.managed:
    - name: /data/logstash/conf.d/000_logstash.conf
    - source: salt://elk/files/logstash.conf.jinja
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
    - listen_in:
        - service: logstash

elk_logstash_local_config_dp_remove_self_conf:
  file.absent:
    - name: /data/logstash/conf.d/self.conf

elk_logstash_local_config_dp_self_conf:
  file.managed:
    - name: /data/logstash/conf.d/000_self.conf
    - source: salt://elk/files/self_logstash.conf.jinja
    - mode: 0644
    - template: jinja
    - user: {{ user }}
    - group: {{ group }}
    - defaults:
        elk_hosts: {{ elk_hosts }}
    - listen_in:
        - service: logstash

elk_logstash_local_config_dp_remove_symphony_conf:
  file.absent:
    - name: /data/logstash/conf.d/symphony.conf

elk_logstash_local_config_dp_symphony_conf:
  file.managed:
    - name: /data/logstash/conf.d/000_symphony.conf
    - source: salt://elk/files/symphony_logstash.conf.jinja
    - mode: 0644
    - template: jinja
    - user: {{ user }}
    - group: {{ group }}
    - defaults:
        symphony_client_logs_log: /data/tomcat/logs/symphony-client-logs.log
        symphony_client_events_log: /data/tomcat/logs/symphony-client-events.log
        symphony_onprem_log: /data/tomcat/logs/symphony-onprem.log
        symphony_cecl_server_log: /data/tomcat/logs/symphony-cecl-server.log
        elk_hosts: {{ elk_hosts }}
    - listen_in:
        - service: logstash

elk_logstash_local_config_dp_remove_tomcat_conf:
  file.absent:
    - name: /data/logstash/conf.d/tomcat.conf

elk_logstash_local_config_dp_tomcat_conf:
  file.managed:
    - name: /data/logstash/conf.d/000_tomcat.conf
    - source: salt://elk/logstash-local/files/operations/000_tomcat_logstash.conf
    - template: jinja
    - mode: 0644
    - user: {{ user }}
    - group: {{ group }}
    - defaults:
        elk_hosts: {{ elk_hosts }}
    - listen_in:
        - service: logstash

elk_logstash_local_config_dp_hadoop_conf:
  file.absent:
    - name: /data/logstash/conf.d/hadoop.conf

elk_logstash_local_config_dp_hbase_conf:
  file.absent:
    - name: /data/logstash/conf.d/hbase.conf

elk_logstash_local_config_dp_remove_nginx_conf:
  file.absent:
    - name: /data/logstash/conf.d/nginx.conf

elk_logstash_local_config_dp_nginx_conf:
  file.managed:
    - name: /data/logstash/conf.d/000_nginx.conf
    - source: salt://elk/files/nginx_logstash.conf
    - template: jinja
    - user: {{ user }}
    - group: {{ group }}
    - defaults:
        elk_hosts: {{ elk_hosts }}
    - mode: 0644
    - listen_in:
        - service: logstash

elk_logstash_local_config_dp_httppost_sh:
  file.managed:
    - name: /opt/logstash/bin/httppost.sh
    - source: salt://elk/files/httppost.sh.jinja
    - template: jinja
    - defaults:
        ls_sensu_api: {{ ls_sensu_api }}
    - user: {{ user }}
    - group: {{ group }}
    - mode: 0750

elk_logstash_local_config_dp_remove_integration_bridge_conf:
  file.absent:
    - name: /data/logstash/conf.d/integration_bridge.conf

elk_logstash_local_config_dp_integration_bridge_conf:
  file.managed:
    - name: /data/logstash/conf.d/000_integration_bridge.conf
    - source: salt://elk/files/integration_bridge_logstash.conf
    - template: jinja
    - user: {{ user }}
    - group: {{ group }}
    - defaults:
        elk_hosts: {{ elk_hosts }}
    - mode: 0644
    - listen_in:
        - service: logstash


elk_logstash_local_config_dp_remove_999_output_kinesis_conf:
    file.absent:
        - name: /data/logstash/conf.d/999_output_kinesis.conf

elk_logstash_local_config_dp_001_filter_metrics_conf:
    file.absent:
        - name: /data/logstash/conf.d/001_filter_metrics.conf

elk_logstash_local_config_dp_002_input_jmx_conf:
  file.absent:
    - name: /data/logstash/conf.d/002_input_jmx.conf

elk_logstash_local_config_dp_remove_jmx_conf_dir:
    file.absent:
       - name: /data/logstash/conf.d/jmx_conf

elk_logstash_local_config_dp_003_input_metricbeat_conf:
    file.absent:
        - name: /data/logstash/conf.d/003_input_metricbeat.conf

elk_logstash_local_config_dp_004_input_tomcat_conf:
    file.absent:
        - name: /data/logstash/conf.d/004_input_tomcat.conf

elk_logstash_local_config_dp_005_input_sbe_logs_conf:
    file.absent:
        - name: /data/logstash/conf.d/005_input_sbe_logs.conf

elk_logstash_local_config_dp_006_input_symphony_client_events_conf:
    file.managed:
        - name: /data/logstash/conf.d/006_input_symphony_client_events.conf
        - source: salt://elk/logstash-local/files/operations/006_input_symphony_client_events.jinja
        - mode: 0644
        - template: jinja
        - user: {{ user }}
        - group: {{ group }}
        - defaults:
            pod_name: {{ pod_name }}
            pod_eid: {{ pod_eid }}
        - listen_in:
            - service: logstash

elk_logstash_local_config_dp_007_input_directory_conf:
    file.absent:
        - name: /data/logstash/conf.d/007_input_directory.conf

elk_logstash_local_config_dp_008_input_kafka_conf:
    file.absent:
        - name: /data/logstash/conf.d/008_input_kafka.conf

elk_logstash_local_config_dp_009_input_mongo_conf:
    file.absent:
        - name: /data/logstash/conf.d/009_input_mongo.conf

elk_logstash_local_config_dp_010_input_zookeeper_conf:
    file.absent:
        - name: /data/logstash/conf.d/010_input_zookeeper.conf

elk_logstash_local_config_dp_011_input_solr_conf:
    file.absent:
        - name: /data/logstash/conf.d/011_input_solr.conf

elk_logstash_local_config_dp_012_input_hadoop_conf:
    file.managed:
        - name: /data/logstash/conf.d/012_input_hadoop.conf
        - replace: False

elk_logstash_local_config_dp_013_input_hbase_conf:
    file.managed:
        - name: /data/logstash/conf.d/013_input_hbase.conf
        - replace: False

elk_logstash_local_config_dp_014_input_nginx_conf:
    file.absent:
        - name: /data/logstash/conf.d/014_input_nginx.conf

elk_logstash_local_config_dp_015_input_generated_conf:
    file.absent:
        - name: /data/logstash/conf.d/015_input_generated.conf


elk_logstash_local_config_dp_service_running:
  service.running:
    - name: logstash
    - enable: False
    - full_restart: True
