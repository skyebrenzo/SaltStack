{% from 'common/env_vars.sls' import env,hostname,domain,
                              pod_defaults,pod_config %}
{% from 'common/jolokia.sls' import jolokia_jar, jolokia_ver -%}
{% set zk_user = salt['pillar.get']('zk:user', 'zookeeper') %}
{% set zk_group = salt['pillar.get']('zk:group', 'zookeeper') %}
{% set zk_id = salt['grains.get']('zk_id', '1') %}
{% set zk_list = salt['grains.get']('zookeepers', [hostname]) %}
{% set zk_list = salt['pillar.get'](pod_config + ':services:zookeeper', zk_list) %}
{% set zk_data_dir = '/data/zookeeper/data' %}
{% set zk_trans_dir = '/data/zookeeper/data' %}
{% set zk_logs_dir = '/data/zookeeper/logs' %}
{% if env == 'dev' %}
{% set enable_zk_metrics = True %}
{% else %}
{% set enable_zk_metrics = False %}
{% endif %}

{% set service_zookeeper_vers = salt['pillar.get'](pod_config + ':service_zookeeper_vers') %}
{% if service_zookeeper_vers == '1:3.7.1-1' %}
{% set zk_dyn_config = True %}
{% else %}
{% set zk_dyn_config = False %}
{% endif %}

{% set enable_zk_metrics = salt['pillar.get'](pod_defaults + ':enable_zk_metrics', enable_zk_metrics) %}
{% set enable_zk_metrics = salt['pillar.get'](pod_config + ':enable_zk_metrics', enable_zk_metrics) %}
{% set enable_zk_multi_disk = salt['pillar.get'](pod_defaults + ':enable_zk_multi_disk', False) %}
{% set enable_zk_multi_disk = salt['pillar.get'](pod_config + ':enable_zk_multi_disk', enable_zk_multi_disk) %}
{% if enable_zk_multi_disk %}
{% set zk_data_dir = salt['pillar.get'](pod_defaults + ':zk_data_dir', '/data2/zookeeper/data') %}
{% set zk_data_dir = salt['pillar.get'](pod_config + ':zk_data_dir', zk_data_dir) %}
{% set zk_trans_dir = salt['pillar.get'](pod_defaults + ':zk_trans_dir', '/data3/zookeeper/trans') %}
{% set zk_trans_dir = salt['pillar.get'](pod_config + ':zk_trans_dir', zk_trans_dir) %}
{% set zk_logs_dir = salt['pillar.get'](pod_defaults + ':zk_logs_dir', '/data2/zookeeper/logs') %}
{% set zk_logs_dir = salt['pillar.get'](pod_config + ':zk_logs_dir', zk_logs_dir) %}
{% endif %}
# ==========================================================
{% set min_heap_size = '-Xms' + salt['pillar.get'](pod_config + ':zk_min_heap_size', '750') + 'M' %}
{% set max_heap_size = '-Xmx' + salt['pillar.get'](pod_config + ':zk_max_heap_size', '750') + 'M' %}
{% set zk_opt = salt['pillar.get'](pod_config + ':zk_opt', '-XX:+UseParallelGC') %}
{% set topology = salt['pillar.get'](pod_config + ':topology') %}
#set GC variables for 1m, ca1x1 and allinone pods
{% if topology in ['ca_1x1','1m','allinone'] %}
{% set min_heap_size = '-Xms' + salt['pillar.get'](pod_config + ':zk_min_heap_size', '750') + 'M' %}
{% set max_heap_size = '-Xmx' + salt['pillar.get'](pod_config + ':zk_max_heap_size', '750') + 'M' %}
{% endif %}
 #set GC variables for 3m, ca1x3
{% if topology in ['ca_1x3','3m'] %}
{% set min_heap_size = '-Xms' + salt['pillar.get'](pod_config + ':zk_min_heap_size', '512') + 'M' %}
{% set max_heap_size = '-Xmx' + salt['pillar.get'](pod_config + ':zk_max_heap_size', '512') + 'M' %}
{% endif %}
# ==========================================================

zk_data_dir:
  file.directory:
    - name: {{ zk_data_dir }}
    - user: {{ zk_user }}
    - group: {{ zk_group }}
    - mode: 750
    - makedirs: True
    - recurse:
      - user
      - group
   
zk_trans_dir:
  file.directory:
    - name: {{ zk_trans_dir }}
    - user: {{ zk_user }}
    - group: {{ zk_group }}
    - mode: 750
    - makedirs: True
    - recurse:
      - user
      - group

zk_logs_dir:
  file.directory:
    - name: {{ zk_logs_dir }}
    - user: {{ zk_user }}
    - group: {{ zk_group }}
    - mode: 750
    - makedirs: True
    - recurse:
      - user
      - group

zk_server_id:
  file.managed:
    - name: {{ zk_data_dir }}/myid
    - user: {{ zk_user }}
    - group: {{ zk_group }}
    - mode: 640
    - contents: "{{ zk_id }}"

zk_server_config:
  file.managed:
    - name: /data/zookeeper/config/zoo.cfg
    - source: salt://zk/files/zoo.jinja
    - user: {{ zk_user }}
    - group: {{ zk_group }}
    - mode: 640
    - template: jinja
    - defaults:
        zk_list: {{ zk_list|json_encode_list }}
        zk_ports: '2182:2183'
        domain: {{ domain }}
        zk_data_dir: {{ zk_data_dir }}
        zk_trans_dir: {{ zk_trans_dir }}
        zk_logs_dir: {{ zk_logs_dir }}
        zk_dyn_config: {{ zk_dyn_config }}

{% if zk_dyn_config == True %}
zk_dynamic_server_config:
  file.managed:
    - name: /data/zookeeper/config/dyn-zoo.cfg
    - source: salt://zk/files/dyn-zoo.jinja
    - user: {{ zk_user }}
    - group: {{ zk_group }}
    - mode: 640
    - template: jinja
    - defaults:
        zk_list: {{ zk_list|json_encode_list }}
        zk_ports: '2182:2183'
        domain: {{ domain }}
{% endif %}

zk_server_environment_config:
  file.managed:
    - name: /data/zookeeper/config/environment.properties
    - source: salt://zk/files/environment.jinja
    - user: {{ zk_user }}
    - group: {{ zk_group }}
    - mode: 640
    - template: jinja
    - defaults:
        min_heap_size: {{ min_heap_size }}
        max_heap_size: {{ max_heap_size }}
        zk_logs_dir: {{ zk_logs_dir }}
        zk_opt: {{zk_opt}}

zk_server_log4j_config:
  file.managed:
    - name: /data/zookeeper/config/log4j.properties
    - source: salt://zk/files/log4j.jinja
    - user: {{ zk_user }}
    - group: {{ zk_group }}
    - mode: 640
    - template: jinja
    - defaults:
        zk_logs_dir: {{ zk_logs_dir }}

zk_server_systemd_service:
  file.managed:
    - name: /etc/systemd/system/zookeeper.service
    - source: salt://zk/files/zookeeper_service.jinja
    - template: jinja
    - defaults:
        enable_zk_metrics: {{ enable_zk_metrics }}
        jolokia_jar:       {{ jolokia_jar }}
        zk_opt: {{zk_opt}}
        zk_dyn_config: {{ zk_dyn_config }}

zk_server_systemd_reload:
  cmd.run:
    - name: systemctl daemon-reload
