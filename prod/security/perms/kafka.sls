{% from 'common/env_vars.sls' import stype %}

perms_kafka_start:
  cmd.run:
    - name: echo "checking security perms:"" kafka"

{% if stype == 'kafka' or 'kafka' in stype %}

perms_kafka_opt:
  file.directory:
    - name: /opt/kafka
    - user: kafka
    - group: kafka
    - file_mode: 640
    - dir_mode: 750
    - recurse:
      - user
      - group
      - mode

perms_kafka_data:
  file.directory:
    - name: /data/kafka
    - user: kafka
    - group: kafka
    - file_mode: 640
    - dir_mode: 750
    - recurse:
      - user
      - group
      - mode

perms_kafka_opt_exe:
  cmd.run:
    - name: chmod u+x,g+x *.sh
    - cwd: /opt/kafka/bin

{% endif %}
