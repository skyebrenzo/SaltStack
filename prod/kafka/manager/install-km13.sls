{% from 'common/env_vars.sls' import env,user,group,repo_base_url %}

kafka_manager_images_dir:
  file.directory:
    - name: /opt/images
    - user: {{ user }}
    - group: {{ group }}
    - mode: 755

kafka_manager_zip_file:
  file.managed:
    - name: /opt/images/kafka-manager-1.3.1.8.zip
    - source: {{ repo_base_url }}/artifactory/simple/services/kafka-manager/kafka-manager/kafka-manager-1.3.1.8.zip
    - source_hash: md5=c61189c5721c7698ec352650247b1bfb
    - user: {{ user }}
    - group: {{ group }}
    - mode: 640

kafka_manager_unzip:
  cmd.run:
    - name: unzip /opt/images/kafka-manager-1.3.1.8.zip
    - cwd: /opt
    - unless: test -d /opt/kafka-manager-1.3.1.8

