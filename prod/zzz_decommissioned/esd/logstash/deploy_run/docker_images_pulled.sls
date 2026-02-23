# State to pull the ES Dashboard docker images from the docker registry
#
{%
  from 'esd/logstash/vars.jinja' import
    esd_logstash_version,
    docker_registry,
    docker_repo,
    with context
%}

# Default version - pulls the version with the 'current' tag.
{% set esd_logstash_version = esd_logstash_version or 'current' %}

esd-docker-images-pulled:
  cmd.run:
    - name: |
        docker pull {{docker_registry}}/{{docker_repo}}/esd_logstash:{{esd_logstash_version}}
