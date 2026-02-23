{% from 'common/env_vars.sls' import env,pod_defaults,pod_config %}
{% set dirs_list = ['zookeeper', 'mongo', 'kafka', 'solr', 'tomcat',
                    'hadoop', 'hbase', 'dfs',
                    'elasticsearch', 'logstash', 'kibana', 'nginx',
                    'dcm', 'wenger', 'sftp',
                    'bin', 'certs', 'images', 'utils', 'xpod','jolokia'] %}

{% for dir in dirs_list %}

wipe_data_{{ dir }}:
  cmd.run:
    - name: rm -rf /data/{{ dir }}

{% endfor %}


{% set enable_zk_multi_disk = salt['pillar.get'](pod_defaults + ':enable_zk_multi_disk', False) %}
{% set enable_zk_multi_disk = salt['pillar.get'](pod_config + ':enable_zk_multi_disk', enable_zk_multi_disk) %}

{% if enable_zk_multi_disk %}
wipe_date2_and_data3:
  cmd.run:
    - name: rm -rf /data[23]/*
{% endif %}
