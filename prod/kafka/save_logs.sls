{% from 'common/env_vars.sls' import user,group %}

kafka_save_logs_tmp:
  file.directory:
    - name: /data/tmp
    - user: {{ user }}
    - group: {{ group }}
    - mode: 775

kafka_save_logs_rm_last:
  cmd.run:
    - name: rm -rf /data/tmp/kafka/logs.last

kafka_save_logs_dir:
  file.directory:
    - name: /data/tmp/kafka
    - user: kafka
    - group: kafka

kafka_save_logs:
  cmd.run:
    - name: cp -pr /data/kafka/logs /data/tmp/kafka/logs.last

