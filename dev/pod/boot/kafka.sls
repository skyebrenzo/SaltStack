{% from 'common/env_vars.sls' import old_pod,domain,zk_list,zk_quorum2 %}

{% set repl_factor = (zk_list|length / 2)|round|int %}
{% set partitions = zk_list|length %}

{% set kafka_boot = salt['grains.get']('kafka_boot', False) %}

{% set user = 'kafka' %}
{% set group = 'kafka' %}

{% if kafka_boot == True %} #{

pod_boot_kafka_test2:
  cmd.run:
    - name: echo zk_quorum {{ zk_quorum2 }}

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
        zk_quorum: {{ zk_quorum2 }}
        repl_factor: {{ repl_factor }}
        partitions: {{ partitions }}

pod_boot_kafka_kafka_create_topics:
  cmd.run:
    - name: /data/bin/create_topics_tls.sh {{ old_pod }}
    - runas: {{ user }}

{% endif %}
