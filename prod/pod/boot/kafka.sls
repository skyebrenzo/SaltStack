{% from 'common/env_vars.sls' import old_pod,domain %}

{% set zk_list = salt['grains.get']('zookeepers', '') %}
{% set separator = '.' + domain + ':2181,' %}
{% set zk_quorum = zk_list|join(separator) + '.' + domain + ':2181' %}

{% set repl_factor = (zk_list|length / 2)|round|int %}
{% set partitions = zk_list|length %}

{% set kafka_boot = salt['grains.get']('kafka_boot', False) %}

{% set user = 'kafka' %}
{% set group = 'kafka' %}

{% if kafka_boot == True %} #{

pod_boot_kafka_test2:
  cmd.run:
    - name: echo zk_quorum {{ zk_quorum }}

#-------------------------------------------------------------------------------
# create dirs
#-------------------------------------------------------------------------------
pod_boot_kafka_bin_dir:
  file.directory:
    - name: /data/bin
    - user: {{ user }}
    - group: {{ group }}
    - mode: 755
    - makedirs: True

#-------------------------------------------------------------------------------
# create kafka topics
#-------------------------------------------------------------------------------
pod_boot_kafka_create_topics_sh:
  file.managed:
    - name: /data/bin/create_topics_tls.sh
    - source: salt://bin/create_topics_tls.jinja
    - user: {{ user }}
    - group: {{ group }}
    - mode: 755
    - template: jinja
    - defaults:
        zk_quorum: {{ zk_quorum }}
        repl_factor: {{ repl_factor }}
        partitions: {{ partitions }}

pod_boot_kafka_kafka_create_topics:
  cmd.run:
    - name: /data/bin/create_topics_tls.sh {{ old_pod }}
    - runas: {{ user }}

{% endif %}
