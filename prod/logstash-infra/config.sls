{% from 'common/env_vars.sls' import client_short,env,stype,os,hostname,domain,
                                     pod_name,pod_defaults,pod_config,zk_quorum,public_pod %}
{% from 'elk/env_vars.sls' import elk_url  %}

{% set user = pillar['elk']['master']['logstash']['user'] %}
{% set group = pillar['elk']['master']['logstash']['group'] %}


{% set ls_sensu_api = salt['pillar.get'](pod_config + ':ls_sensu_api') %}
{% if ls_sensu_api is not defined or ls_sensu_api == '' %}
{% set ls_sensu_api = salt['pillar.get'](pod_defaults + ':ls_sensu_api') %}
{% endif %}

{% set wenger_dir = '/data/utils' %}
{% set wenger_log_dir = wenger_dir + '/logs' %}

{% set ls_heap_size = salt['pillar.get'](pod_name + ':max_heap_size:logstash', '7168') + 'm' %}

{% set aws_kinesis_region = 'us-east-1' %}


{% set aws_access_key = salt['pillar.get'](pod_config + ':access_keys:' + client_short + '-file-upload' + ':access_key') %}
{% set aws_access_key = salt['pillar.get'](pod_config + ':access_keys:' + pod_name + '-file-upload' + ':access_key', aws_access_key) %}

{% set aws_secret_key = salt['pillar.get'](pod_config + ':access_keys:' + client_short + '-file-upload' + ':secret_access_key') %}
{% set aws_secret_key = salt['pillar.get'](pod_config + ':access_keys:' + pod_name + '-file-upload' + ':secret_access_key', aws_secret_key) %}


{% set kinesis_ckeckpoint_interval_seconds = '120' %}

{% set mbean_config_path = '/data/logstash/conf.d/jmx_conf' %}

{% set jmx_port_logstash_jvm = pillar['elk']['master']['logstash']['jmx_port'] %}

{% set metricbeat_port = '5044' %}

{% set influxdb_host = pillar[pod_defaults]['influxdb_host'] %}
{% set influxdb_port = pillar[pod_defaults]['influxdb_port_http'] %}

{% set elastic_search_hosts  = pillar[pod_defaults]['metrics_elastic_search_host'] %}
{% set elastic_search_region = pillar[pod_defaults]['metrics_elastic_search_region'] %}

{% set logstash_consumer_host = hostname  %}
{% set patterns_dir = '["/data/logstash/patterns"]' %}

logstash_infa_config_install_logstash:
  pkg.installed:
    - name: logstash
    - version: 2.3.4-2
    - fromrepo: symphony_services
    - listen_in:
       - service: logstash


logstash_infa_config_perms_opt_logstash:
  file.directory:
    - name: /opt/logstash
    - user: {{ user }}
    - group: {{ group }}
    - makedirs: True
    - recurse:
      - user
      - group

logstash_infa_config_perms_data_logstash:
  file.directory:
    - name: /data/logstash
    - user: {{ user }}
    - group: {{ group }}
    - makedirs: True
    - recurse:
      - user
      - group

logstash_infra_config_patterns_dir:
  file.directory:
    - name: /data/logstash/patterns
    - mode: 755
    - user: {{ user }}
    - group: {{ group }}


logstash_infra_config_certs:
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

logstash_infra_config_properties:
  file.managed:
    - name: /data/logstash/logstash.properties
    - source: salt://logstash-infra/files/logstash.properties
    - user: {{ user }}
    - group: {{ group }}
    - mode: 0644
    - template: jinja
    - defaults:
        ls_heap_size: {{ ls_heap_size }}
        jmx_remote_port: {{ jmx_port_logstash_jvm }}
    - listen_in:
        - service: logstash

logstash_infra_config_nginx_patterns:
  file.managed:
    - name: /data/logstash/patterns/nginx
    - source: salt://nginx/files/nginx.patterns
    - user: {{ user }}
    - group: {{ group }}
    - mode: 0644
    - listen_in:
        - service: logstash

logstash_infra_config_mongodb_patterns:
  file.managed:
    - name: /data/logstash/patterns/mongodb
    - source: salt://elk/files/mongodb.patterns
    - user: {{ user }}
    - group: {{ group }}
    - mode: 0644
    - listen_in:
        - service: logstash


logstash_infra_config_hbase_patterns:
  file.managed:
    - name: /data/logstash/patterns/hbase
    - source: salt://elk/files/hbase.patterns
    - user: {{ user }}
    - group: {{ group }}
    - mode: 0644
    - listen_in:
        - service: logstash

logstash_infra_config_catalina_patterns:
  file.managed:
    - name: /data/logstash/patterns/catalina
    - source: salt://elk/files/catalina.patterns
    - user: {{ user }}
    - group: {{ group }}
    - mode: 0644
    - listen_in:
        - service: logstash

logstash_infra_config_conf_dir:
  file.directory:
    - name: /data/logstash/conf.d
    - mode: 755
    - user: {{ user }}
    - group: {{ group }}

logstash_infra_config_log_dir:
  file.directory:
    - name: /data/logstash/log
    - mode: 755
    - user: {{ user }}
    - group: {{ group }}

logstash_infra_config_sincedbs_dir:
  file.directory:
    - name: /data/logstash/sincedbs
    - mode: 755
    - user: {{ user }}
    - group: {{ group }}

logstash_infra_config_httppost_sh:
  file.managed:
    - name: /opt/logstash/bin/httppost.sh
    - source: salt://elk/files/httppost.sh.jinja
    - template: jinja
    - defaults:
        ls_sensu_api: {{ ls_sensu_api }}
    - user: {{ user }}
    - group: {{ group }}
    - mode: 0750

logstash_infra_config_cp_plugin_input_kinesis:
    file.managed:
        - name: /data/logstash/plugins/logstash-input-kinesis-1.4.4-java.gem
        - source: salt://elk/logstash/files/plugins/logstash-input-kinesis-1.4.4-java.gem
        - makedirs: true
        - mode: 0644
        - user: {{ user }}
        - group: {{ group }}
        - unless: test -f /data/logstash/plugins/logstash-input-kinesis-1.4.4-java.gem
        - listen_in:
            - service: logstash

logstash_infra_config_cp_plugin_output_firehose:
    file.managed:
        - name: /data/logstash/plugins/logstash-output-firehose-0.0.2.gem
        - source: salt://elk/logstash/files/plugins/logstash-output-firehose-0.0.2.gem
        - makedirs: true
        - mode: 0644
        - user: {{ user }}
        - group: {{ group }}
        - unless: test -f /data/logstash/plugins/logstash-output-firehose-0.0.2.gem
        - listen_in:
            - service: logstash

logstash_infra_config_install_plugins:
    cmd.script:
        - name: install_logstash_plugins
        - source: salt://elk/logstash/files/scripts/logstash-install-plugin.sh
        - cwd: /
        - user: {{ user }}
        - group: {{ group }}
        - unless: test -d /opt/logstash/vendor/local_gems
        - listen_in:
            - service: logstash

logstash_infra_config_997_metricbeat_output_conf:
    file.managed:
        - name: /data/logstash/conf.d/997_metricbeat_output.conf
        - source: salt://logstash-infra/files/logstash/commons/997_metricbeat_output.jinja
        - defaults:
            host: {{ influxdb_host }}
            port: {{ influxdb_port }}
            db: "data_pipeline_kinesis"
        - mode: 0644
        - user: {{ user }}
        - group: {{ group }}
        - template: jinja
        - listen_in:
            - service: logstash

logstash_infra_config_998_output_influxdb_conf:
    file.managed:
        - name: /data/logstash/conf.d/998_output_influxdb.conf
        - source: salt://logstash-infra/files/logstash/commons/998_output_influxdb.jinja
        - defaults:
            host: {{ influxdb_host }}
            port: {{ influxdb_port }}
            db: "data_pipeline_kinesis"
        - mode: 0644
        - user: {{ user }}
        - group: {{ group }}
        - template: jinja
        - listen_in:
            - service: logstash

logstash_infra_config_remove_000_input_kinesis_conf:
    file.absent:
        - name: /data/logstash/conf.d/000_input_kinesis.conf

logstash_infra_config_999_input_kinesis_conf:
    file.managed:
        - name: /data/logstash/conf.d/999_input_kinesis.conf
        - source: salt://logstash-infra/files/logstash/commons/999_input_kinesis.jinja
        - defaults:
            kinesis_stream_metrics: metrics-{{ env }}
            kinesis_stream_ops: ops-{{ env }}
            region: {{ aws_kinesis_region }}
            aws_access_key: {{ aws_access_key }}
            aws_secret_key: {{ aws_secret_key }}
            kinesis_ckeckpoint_interval_seconds: {{ kinesis_ckeckpoint_interval_seconds }}
        - mode: 0644
        - user: {{ user }}
        - group: {{ group }}
        - template: jinja
        - listen_in:
            - service: logstash


logstash_infra_config_001_common_input_filter_conf:
    file.managed:
        - name: /data/logstash/conf.d/001_common_input_filter.conf
        - source: salt://logstash-infra/files/logstash/operations/001_common_input_filter.conf
        - mode: 0644
        - user: {{ user }}
        - group: {{ group }}
        - listen_in:
            - service: logstash

logstash_infra_config_002_input_jmx_conf:
    file.managed:
        - name: /data/logstash/conf.d/002_input_jmx.conf
        - source: salt://logstash-infra/files/logstash/operations/002_input_jmx.jinja
        - defaults:
            mbean_config_path: {{ mbean_config_path }}
            polling_frequency: 60
            number_of_workers: 4
        - mode: 0644
        - user: {{ user }}
        - group: {{ group }}
        - template: jinja
        - listen_in:
            - service: logstash


logstash_infra_config_003_metric_generated_conf:
    file.managed:
        - name: /data/logstash/conf.d/003_metric_generated.conf
        - source: salt://logstash-infra/files/logstash/operations/003_metric_generated.jinja
        - defaults:
            logstash_consumer_host: {{ logstash_consumer_host }}
            pod_name: {{ pod_name }}
            flush_interval: 60
        - mode: 0644
        - user: {{ user }}
        - group: {{ group }}
        - template: jinja
        - listen_in:
            - service: logstash


logstash_infra_config_006_onprem_logs_conf:
    file.managed:
        - name: /data/logstash/conf.d/006_onprem_logs.conf
        - source: salt://logstash-infra/files/logstash/operations/006_onprem_logs.jinja
        - defaults:
            elastic_search_hosts: '{{ elastic_search_hosts }}'
            region: {{ elastic_search_region }}
            aws_access_key: {{ aws_access_key }}
            aws_secret_key: {{ aws_secret_key }}
        - mode: 0644
        - user: {{ user }}
        - group: {{ group }}
        - template: jinja
        - listen_in:
            - service: logstash


logstash_infra_config_011_tomcat_app_conf:
    file.managed:
        - name: /data/logstash/conf.d/011_tomcat_app.conf
        - source: salt://logstash-infra/files/logstash/operations/011_tomcat_app.jinja
        - defaults:
            elastic_search_hosts: '{{ elastic_search_hosts }}'
            region: {{ elastic_search_region }}
            aws_access_key: {{ aws_access_key }}
            aws_secret_key: {{ aws_secret_key }}
        - mode: 0644
        - user: {{ user }}
        - group: {{ group }}
        - template: jinja
        - listen_in:
            - service: logstash


logstash_infra_config_012_local_access_conf:
    file.managed:
        - name: /data/logstash/conf.d/012_local_access.conf
        - source: salt://logstash-infra/files/logstash/operations/012_catalinaaccess.jinja
        - defaults:
            elastic_search_hosts: '{{ elastic_search_hosts }}'
            region: {{ elastic_search_region }}
            aws_access_key: {{ aws_access_key }}
            aws_secret_key: {{ aws_secret_key }}
        - mode: 0644
        - user: {{ user }}
        - group: {{ group }}
        - template: jinja
        - listen_in:
            - service: logstash


logstash_infra_config_013_catalina_conf:
    file.managed:
        - name: /data/logstash/conf.d/013_catalina.conf
        - source: salt://logstash-infra/files/logstash/operations/013_catalina.jinja
        - defaults:
            elastic_search_hosts: '{{ elastic_search_hosts }}'
            region: {{ elastic_search_region }}
            aws_access_key: {{ aws_access_key }}
            aws_secret_key: {{ aws_secret_key }}
            patterns_dir: '{{ patterns_dir }}'
        - mode: 0644
        - user: {{ user }}
        - group: {{ group }}
        - template: jinja
        - listen_in:
            - service: logstash


logstash_infra_config_014_catalina_gc_conf:
    file.managed:
        - name: /data/logstash/conf.d/014_catalina_gc.conf
        - source: salt://logstash-infra/files/logstash/operations/014_catalina_gc.jinja
        - defaults:
            elastic_search_hosts: '{{ elastic_search_hosts }}'
            region: {{ elastic_search_region }}
            aws_access_key: {{ aws_access_key }}
            aws_secret_key: {{ aws_secret_key }}
        - mode: 0644
        - user: {{ user }}
        - group: {{ group }}
        - template: jinja
        - listen_in:
            - service: logstash

logstash_infra_config_015_audit.conf:
    file.absent:
        - name: /data/logstash/conf.d/015_audit.conf

logstash_infra_config_016_mongo_conf:
    file.managed:
        - name: /data/logstash/conf.d/016_mongo.conf
        - source: salt://logstash-infra/files/logstash/operations/016_mongo.jinja
        - defaults:
            elastic_search_hosts: '{{ elastic_search_hosts }}'
            region: {{ elastic_search_region }}
            aws_access_key: {{ aws_access_key }}
            aws_secret_key: {{ aws_secret_key }}
            patterns_dir: '{{ patterns_dir }}'
        - mode: 0644
        - user: {{ user }}
        - group: {{ group }}
        - template: jinja
        - listen_in:
            - service: logstash

logstash_infra_config_017_kafka_conf:
    file.managed:
        - name: /data/logstash/conf.d/017_kafka.conf
        - source: salt://logstash-infra/files/logstash/operations/017_kafka.jinja
        - defaults:
            elastic_search_hosts: '{{ elastic_search_hosts }}'
            region: {{ elastic_search_region }}
            aws_access_key: {{ aws_access_key }}
            aws_secret_key: {{ aws_secret_key }}
        - mode: 0644
        - user: {{ user }}
        - group: {{ group }}
        - template: jinja
        - listen_in:
            - service: logstash

logstash_infra_config_018_zookeeper_conf:
    file.managed:
        - name: /data/logstash/conf.d/018_zookeeper.conf
        - source: salt://logstash-infra/files/logstash/operations/018_zookeeper.jinja
        - defaults:
            elastic_search_hosts: '{{ elastic_search_hosts }}'
            region: {{ elastic_search_region }}
            aws_access_key: {{ aws_access_key }}
            aws_secret_key: {{ aws_secret_key }}
            host: {{ influxdb_host }}
            port: {{ influxdb_port }}
            db: "data_pipeline_kinesis"
        - mode: 0644
        - user: {{ user }}
        - group: {{ group }}
        - template: jinja
        - listen_in:
            - service: logstash

logstash_infra_config_019_hadoop_conf:
    file.managed:
      - name: /data/logstash/conf.d/019_hadoop.conf
      - source: salt://logstash-infra/files/logstash/operations/019_hadoop.jinja
      - defaults:
          elastic_search_hosts: '{{ elastic_search_hosts }}'
          region: {{ elastic_search_region }}
          aws_access_key: {{ aws_access_key }}
          aws_secret_key: {{ aws_secret_key }}
      - mode: 0644
      - user: {{ user }}
      - group: {{ group }}
      - template: jinja
      - listen_in:
          - service: logstash

logstash_infra_config_020_hbase_conf:
    file.managed:
        - name: /data/logstash/conf.d/020_hbase.conf
        - source: salt://logstash-infra/files/logstash/operations/020_hbase.jinja
        - defaults:
            elastic_search_hosts: '{{ elastic_search_hosts }}'
            region: {{ elastic_search_region }}
            aws_access_key: {{ aws_access_key }}
            aws_secret_key: {{ aws_secret_key }}
            patterns_dir: '{{ patterns_dir }}'
        - mode: 0644
        - user: {{ user }}
        - group: {{ group }}
        - template: jinja
        - listen_in:
            - service: logstash

logstash_infra_config_021_solr_conf:
    file.managed:
        - name: /data/logstash/conf.d/021_solr.conf
        - source: salt://logstash-infra/files/logstash/operations/021_solr.jinja
        - defaults:
            elastic_search_hosts: '{{ elastic_search_hosts }}'
            region: {{ elastic_search_region }}
            aws_access_key: {{ aws_access_key }}
            aws_secret_key: {{ aws_secret_key }}
        - mode: 0644
        - user: {{ user }}
        - group: {{ group }}
        - template: jinja
        - listen_in:
            - service: logstash

logstash_infra_config_022_nginxerror_conf:
    file.managed:
        - name: /data/logstash/conf.d/022_nginxerror.conf
        - source: salt://logstash-infra/files/logstash/operations/022_nginxerror.jinja
        - defaults:
            elastic_search_hosts: '{{ elastic_search_hosts }}'
            region: {{ elastic_search_region }}
            aws_access_key: {{ aws_access_key }}
            aws_secret_key: {{ aws_secret_key }}
        - mode: 0644
        - user: {{ user }}
        - group: {{ group }}
        - template: jinja
        - listen_in:
            - service: logstash

logstash_infra_config_023_nginxaccess_conf:
    file.managed:
        - name: /data/logstash/conf.d/023_nginxaccess.conf
        - source: salt://logstash-infra/files/logstash/operations/023_nginxaccess.jinja
        - defaults:
            elastic_search_hosts: '{{ elastic_search_hosts }}'
            region: {{ elastic_search_region }}
            aws_access_key: {{ aws_access_key }}
            aws_secret_key: {{ aws_secret_key }}
            host: {{ influxdb_host }}
            port: {{ influxdb_port }}
            db: "data_pipeline_kinesis"
        - mode: 0644
        - user: {{ user }}
        - group: {{ group }}
        - template: jinja
        - listen_in:
            - service: logstash

logstash_infra_config_024_ops_event_conf:
    file.managed:
        - name: /data/logstash/conf.d/024_ops_event.conf
        - source: salt://logstash-infra/files/logstash/operations/024_ops_event.jinja
        - defaults:
            elastic_search_hosts: '{{ elastic_search_hosts }}'
            region: {{ elastic_search_region }}
            aws_access_key: {{ aws_access_key }}
            aws_secret_key: {{ aws_secret_key }}
        - mode: 0644
        - user: {{ user }}
        - group: {{ group }}
        - template: jinja
        - listen_in:
            - service: logstash

logstash_infra_config_jmx_conf_logstash_jvm:
    file.managed:
        - name: {{ mbean_config_path }}/logstash_jvm.json
        - source: salt://logstash-infra/files/logstash/jmx_conf/logstash_jvm.json.jinja
        - mode: 0644
        - user: {{ user }}
        - group: {{ group }}
        - makedirs: true
        - template: jinja
        - defaults:
            pod_name: {{ pod_name }}
            host: {{ hostname }}
            port: {{ jmx_port_logstash_jvm }}
        - listen_in:
            - service: logstash

logstash_infra_config_100_logstash_jmx_conf:
    file.managed:
        - name: /data/logstash/conf.d/100_logstash_jmx.conf
        - source: salt://logstash-infra/files/logstash/operations/100_logstash_jmx.jinja
        - mode: 0644
        - user: {{ user }}
        - group: {{ group }}
        - template: jinja
        - defaults:
            pod_name: {{ pod_name }}
            mbean_config_path: {{ mbean_config_path }}
            polling_frequency: 60
            number_of_workers: 4
        - listen_in:
            - service: logstash


logstash_infra_config_service_running:
  service.running:
    - name: logstash
    - enable: False
    - full_restart: True
