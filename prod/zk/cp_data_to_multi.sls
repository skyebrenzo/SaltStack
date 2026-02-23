{% from 'common/env_vars.sls' import env,hostname,domain,
                              pod_defaults,pod_config %}

{% set zk_user = salt['pillar.get']('zk:user', 'zookeeper') %}
{% set zk_group = salt['pillar.get']('zk:group', 'zookeeper') %}

{% set zk_data_dir = '/data/zookeeper/data' %}
{% set zk_trans_dir = '/data/zookeeper/data' %}
{% set zk_logs_dir = '/data/zookeeper/logs' %}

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

{% set min_heap_size = '-Xms' + salt['pillar.get'](pod_config + ':zk_min_heap_size', '256') + 'M' %}
{% set max_heap_size = '-Xmx' + salt['pillar.get'](pod_config + ':zk_max_heap_size', '256') + 'M' %}

zk_cp_data_last:
  cmd.run:
    - name: rm -rf {{ zk_data_dir }}.last; mv {{ zk_data_dir }} {{ zk_data_dir }}.last
    - onlyif: test -d {{ zk_data_dir }}
    - failhard: True

zk_cp_trans_last:
  cmd.run:
    - name: rm -rf {{ zk_trans_dir }}.last; mv {{ zk_trans_dir }} {{ zk_trans_dir }}.last
    - onlyif: test -d {{ zk_trans_dir }}
    - failhard: True

zk_cp_logs_last:
  cmd.run:
    - name: rm -rf {{ zk_logs_dir }}.last; mv {{ zk_logs_dir }} {{ zk_logs_dir }}.last
    - onlyif: test -d {{ zk_logs_dir }}
    - failhard: True

zk_data_dir:
  file.directory:
    - name: {{ zk_data_dir }}
    - user: {{ zk_user }}
    - group: {{ zk_group }}
    - mode: 750
    - makedirs: True

zk_trans_dir:
  file.directory:
    - name: {{ zk_trans_dir }}
    - user: {{ zk_user }}
    - group: {{ zk_group }}
    - mode: 750
    - makedirs: True

zk_logs_dir:
  file.directory:
    - name: {{ zk_logs_dir }}
    - user: {{ zk_user }}
    - group: {{ zk_group }}
    - mode: 750
    - makedirs: True

zk_cp_data:
  cmd.run:
    - name: cp -pr /data/zookeeper/data/* {{ zk_data_dir }}
    - onlyif: test -d '/data/zookeeper/data'
    - failhard: True

zk_cp_data_trim:
  cmd.run:
    - name: rm -f {{ zk_data_dir }}/*/log.*
    - onlyif: test -d {{ zk_data_dir }}
    - failhard: True

zk_cp_trans:
  cmd.run:
    - name: cp -pr /data/zookeeper/data/* {{ zk_trans_dir }}
    - onlyif: test -d '/data/zookeeper/data'
    - failhard: True

zk_cp_trans_trim:
  cmd.run:
    - name: rm -f {{ zk_trans_dir }}/*/snapshot.* {{ zk_trans_dir }}/*/*Epoch {{ zk_trans_dir }}/myid
    - onlyif: test -d {{ zk_trans_dir }}
    - failhard: True

zk_cp_logs:
  cmd.run:
    - name: cp -pr /data/zookeeper/logs/* {{ zk_logs_dir }}
    - onlyif: test -d '/data/zookeeper/logs'
    - failhard: True

