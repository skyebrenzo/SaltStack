{% from 'common/env_vars.sls' import env,stype,os,hostname,domain,
                                     pod_config %}

{% set user = 'centos' %}
{% set group = 'centos' %}

{% set pod = salt['grains.get']('pod', '') %}
{% set kafka_broker_id = salt['grains.get']('kafka_broker_id', '0') %}
{% set kafka_server = hostname + '.' + domain %}

{% set zk_list = salt['grains.get']('zookeepers', [hostname]) %}
{% set separator = '.' + domain + ':2181,' %}
{% set zk_quorum = zk_list|join(separator) + '.' + domain + ':2181' %}

{% set kafka_jmx_port = salt['pillar.get'](pod_config + ':kafka_jmx_port', '9997') %}

{% set install_dir = '/opt/kafka-manager' %}
{% set web_port = '8080' %}

{% if stype == 'kafka-manager' or 'kafka-manager' in stype %}

kafka_manager_config:
  cmd.run:
    - name: ln -s kafka-manager-1.2.8 kafka-manager
    - cwd: /opt
    - unless: test -L /opt/kafka-manager

kafka_manager_perms:
  cmd.run:
    - name: chown -R centos.centos /opt/kafka-manager/

kafka_manager_zk_comment:
  file.replace:
    - name: /opt/kafka-manager/conf/application.conf
    - pattern: ^kafka-manager\.zkhosts.*$
    - repl: ''

kafka_manager_zk:
  file.blockreplace:
    - name: /opt/kafka-manager/conf/application.conf
    - marker_start: "# START managed zone zkhost -DO-NOT-EDIT-"
    - marker_end: "# END managed zone zkhost --"
    - content: |
        kafka-manager.zkhosts="{{ zk_quorum }}"
    - append_if_not_found: True
    - backup: '.bak'
    - show_changes: True

kafka_manager_service_conf:
  file.managed:
    - name: /etc/systemd/system/kafka-manager.service
    - source: salt://kafka/manager/kafka_manager_service.jinja
    - user: root
    - group: root
    - mode: 0644
    - template: jinja
    - defaults:
        user: {{ user }}
        group: {{ group }}
        install_dir: {{ install_dir }}
        web_port: {{ web_port }}
        environment_props: ''

{% endif %}

