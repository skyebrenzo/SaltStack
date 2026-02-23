{% from 'common/env_vars.sls' import old_pod,domain %}

{% set zk_list = salt['grains.get']('zookeepers', '') %}
{% set separator = '.' + domain + ':2181,' %}
{% set zk_quorum = zk_list|join(separator) + '.' + domain + ':2181' %}

{% set repl_factor = (zk_list|length / 2)|round|int %}
{% set partitions = zk_list|length %}

{% set replicas_list_0 = '0,1,2,3,4' %}
{% set replicas_list_1 = '1,2,3,4,5' %}
{% set replicas_list_2 = '2,3,4,5,6' %}
{% set topics_list_1_part = ['control', 'crossPod', 'offlineNotice', 'presence', 'signal', 'stats', 'trending'] %}
{% set topics_list_3_part = ['deliveryReceipt', 'externalMsg', 'interaction', 'internalMsg', 'lastRead', 'maestroMsg', 'readReceiptMsg', 'triggerEvent'] %}
{% set topics_list = topics_list_1_part|list + topics_list_3_part|list %}

{% set kafka_boot = salt['grains.get']('kafka_boot', False) %}

{% set user = 'kafka' %}
{% set group = 'kafka' %}

{% if kafka_boot == True %} #{

kafka_update_topics_test2:
  cmd.run:
    - name: echo zk_quorum {{ zk_quorum }}

kafka_update_topics_test3:
  cmd.run:
    - name: |
            echo "Full topics list"
{% for topic in topics_list %}
            echo topic {{ topic }}
{% endfor %}


#-------------------------------------------------------------------------------
# create dirs
#-------------------------------------------------------------------------------
kafka_update_topics_bin_dir:
  file.directory:
    - name: /data/bin
    - user: {{ user }}
    - group: {{ group }}
    - mode: 755
    - makedirs: True

#-------------------------------------------------------------------------------
# create kafka topics
#-------------------------------------------------------------------------------
{% for topic in topics_list_1_part %}
kafka_update_topics_{{ topic }}_json:
  file.managed:
    - name: /data/bin/increase_replication_factor_{{ topic }}.json
    - source: salt://kafka/files/increase_replication_factor_1_part_json.jinja
    - user: {{ user }}
    - group: {{ group }}
    - mode: 755
    - template: jinja
    - defaults:
        replicas_list_0: {{ replicas_list_0 }}
        topic: {{ topic }}
{% endfor %}

{% for topic in topics_list_3_part %}
kafka_update_topics_{{ topic }}_json:
  file.managed:
    - name: /data/bin/increase_replication_factor_{{ topic }}.json
    - source: salt://kafka/files/increase_replication_factor_3_part_json.jinja
    - user: {{ user }}
    - group: {{ group }}
    - mode: 755
    - template: jinja
    - defaults:
        replicas_list_0: {{ replicas_list_0 }}
        replicas_list_1: {{ replicas_list_1 }}
        replicas_list_2: {{ replicas_list_2 }}
        topic: {{ topic }}
{% endfor %}

kafka_update_topics_replication_factor_sh:
  file.managed:
    - name: /data/bin/kafka_update_topics_replication_factor.sh
    - source: salt://kafka/files/increase_replication_factor_sh.jinja
    - user: {{ user }}
    - group: {{ group }}
    - mode: 755
    - template: jinja
    - defaults:
        zk_quorum: {{ zk_quorum }}
        topics_list: {{ topics_list }}

kafka_update_topics_partitions_sh:
  file.managed:
    - name: /data/bin/kafka_update_topics_partitions.sh
    - source: salt://kafka/files/increase_partitions_sh.jinja
    - user: {{ user }}
    - group: {{ group }}
    - mode: 755
    - template: jinja
    - defaults:
        zk_quorum: {{ zk_quorum }}
        partitions: {{ partitions }}
        topics_list: {{ topics_list_3_part }}

kafka_update_topics_replication_factor_sh_run:
  cmd.run:
    - name: /data/bin/kafka_update_topics_replication_factor.sh
    - runas: {{ user }}

kafka_update_topics_partitions_sh_run:
  cmd.run:
    - name: /data/bin/kafka_update_topics_partitions.sh
    - runas: {{ user }}

{% endif %}
