# State to push the docker images built to the docker registry

{%
  from 'esd/logstash/vars.jinja' import
    esd_logstash_version,
    docker_registry,
    docker_repo,
    with context
%}

include:
  - esd.logstash.image_build.pillars_validated

esd-docker-images-pushed:
  cmd.run:
    - name: |
        docker push {{docker_registry}}/{{docker_repo}}/esd_logstash:{{esd_logstash_version}}
    - require:
      - sls: esd.logstash.image_build.pillars_validated