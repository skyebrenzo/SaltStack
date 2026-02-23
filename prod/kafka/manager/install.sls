{% from 'common/env_vars.sls' import stype %}

{% if stype == 'kafka-manager' or 'kafka-manager' in stype %}

{% set user = 'centos' %}
{% set group = 'centos' %}

kafka_manager_images_dir:
  file.directory:
    - name: /opt/images
    - user: centos
    - group: centos
    - mode: 755

kafka_manager_zip_file:
  file.managed:
    - name: /opt/images/kafka-manager-1.2.8.zip
    - source: salt://_a_binaries/kafka/kafka-manager-1.2.8.zip
    - user: {{ user }}
    - group: {{ group }}
    - mode: 640

kafka_manager_unzip:
  cmd.run:
    - name: unzip /opt/images/kafka-manager-1.2.8.zip
    - cwd: /opt
    - unless: test -d /opt/kafka-manager-1.2.8

{% endif %}
