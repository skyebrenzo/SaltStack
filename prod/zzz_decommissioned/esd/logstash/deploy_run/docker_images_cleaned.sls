# State to clean up docker containers and images.
#
# This is a jinja template to be populated by variables from vars.jinja.
# These variables may have default values that can be overridden by passing the related pillars in the command line.
# Read the comments on vars.jinja for a detailed description on each one of them.
#
# Authors:
#   Lauro Araujo < lauro.araujo@symphony.com >
#

# Jinja var import
{%
  from 'esd/logstash/vars.jinja' import
    docker_registry,
    docker_repo,
    esd_logstash_version,
    esd_tmp_dir,
    with context
%}

# Default version - cleans all images but the one with the 'current' tag.
{% set esd_logstash_version = esd_logstash_version or 'current' %}

# Using fgrep in the 'docker rmi' expression because version numbers contains dots which interfere with the regex.
esd-logstash-docker-images-cleaned:
  cmd.run:
    - name: |
        cd {{ esd_tmp_dir }}/logstash
        docker stop $(docker ps | grep esd_logstash | awk {'print $1'})
        docker rm $(docker ps -a | grep esd_logstash | awk {'print $1'})
        docker rmi $(docker images | grep '{{ docker_registry }}/{{ docker_repo }}/esd_logstash' | fgrep -v '{{ esd_logstash_version }}' | fgrep -v 'current' | awk {'print $1":"$2'})
        docker images
