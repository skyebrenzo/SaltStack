# State to build the docker images used by the ES Dashboard app.
#
# There are two main images:
# 1. nginx proxy image
# 2. centos7 + jdk8 images shared by the dashboardapp, puller and collector services.
#
# This state depends on these states, in this same order:
# - esd_build.dirs_created
# - esd_build.vim_installed
# - esd_build.wget_installed
# - esd_build.pip_installed
# - esd_build.docker_engine_installed
# - esd_build.docker_compose_installed
# - esd_build.templates_processed
# - esd_build.artifacts_downloaded
#
# This is a jinja template to be populated by variables from vars.jinja.
# These variables may have default values that can be overridden by passing the related pillars in the command line.
# Read the comments on vars.jinja for a detailed description on each one of them.
#
# Authors:
#  Saurabh Garg < saurabh.garg@symphony.com >
#
{%
  from 'esd/logstash/vars.jinja' import
    esd_tmp_dir
    with context
%}

include:
  - esd.logstash.image_build.pillars_validated

esd-images-built:
  cmd.run:
    - name: |
        cd {{ esd_tmp_dir }}/logstash
        docker-compose build
    - require:
      - sls: esd.logstash.image_build.pillars_validated
