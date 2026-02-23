#This state will copy the Docker related files to a temporary location so we can build the docker image

{%
  from 'esd/logstash/vars.jinja' import
    esd_tmp_dir,
    with context
%}

{{esd_tmp_dir}}/logstash/docker-compose.yaml:
  file:
    - managed
    - source: salt://esd/logstash/deploy_run/files/docker-compose.yaml
    - user: root
    - group: root
    - mode: 644
    - template: jinja

{{esd_tmp_dir}}/logstash/logstash-dynamodb.conf:
  file:
    - managed
    - source: salt://esd/logstash/deploy_run/files/logstash-dynamodb.conf
    - user: root
    - group: root
    - mode: 644
    - template: jinja

{{esd_tmp_dir}}/logstash/logstash-logs.conf:
  file:
    - managed
    - source: salt://esd/logstash/deploy_run/files/logstash-logs.conf
    - user: root
    - group: root
    - mode: 644
    - template: jinja