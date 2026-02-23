{%
  from 'esd/logstash/vars.jinja' import
    esd_logstash_version,
    docker_registry,
    docker_repo,
    with context
%}

include:
  - esd.logstash.image_build.pillars_validated

esd-logstash-image-tagged:
  cmd.run:
    - name: |
        docker pull {{docker_registry}}/{{docker_repo}}/esd_logstash:{{esd_logstash_version}}
        docker tag {{docker_registry}}/{{docker_repo}}/esd_logstash:{{esd_logstash_version}} {{docker_registry}}/{{docker_repo}}/esd_logstash:current
        docker push {{docker_registry}}/{{docker_repo}}/esd_logstash:current
    - require:
      - sls: esd.logstash.image_build.pillars_validated
