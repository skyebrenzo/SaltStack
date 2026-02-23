#This state will copy the Docker related files to a temporary location so we can build the docker image

{%
  from 'esd/logstash/vars.jinja' import
    esd_tmp_dir
    with context
%}

{{esd_tmp_dir}}/logstash/docker-compose.yaml:
  file:
    - managed
    - source: salt://esd/logstash/image_build/files/docker-compose.yaml
    - user: root
    - group: root
    - mode: 644
    - template: jinja

{{esd_tmp_dir}}/logstash/Dockerfile:
  file:
    - managed
    - source: salt://esd/logstash/image_build/files/Dockerfile
    - user: root
    - group: root
    - mode: 644
    - template: jinja
