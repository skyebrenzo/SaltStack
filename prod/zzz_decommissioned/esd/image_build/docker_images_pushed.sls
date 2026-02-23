# State to push the docker images built to the docker registry
#
# There are two main images:
# 1. nginx proxy image
# 2. centos7 + jdk8 images shared by the dashboardapp, puller and collector services.
#
# This state depends on these states, in this same order:
# - esd_build.docker_images_tagged
#
# This is a jinja template to be populated by variables from vars.jinja.
# These variables may have default values that can be overridden by passing the related pillars in the command line.
# Read the comments on vars.jinja for a detailed description on each one of them.
#
# Authors:
#   Francisco Portillo < fportillo@daitangroup.com >
#
{%
  from 'esd/image_build/files/vars.jinja' import
    dashboard_app_version_full,
    docker_registry,
    docker_repo,
    with context
%}

include:
  - esd.deploy_run.pillars_validated

esd-docker-images-pushed:
  cmd.run:
    - name: |
        docker push {{docker_registry}}/{{docker_repo}}/esd_nginx:{{dashboard_app_version_full}}
        docker push {{docker_registry}}/{{docker_repo}}/esd_java:{{dashboard_app_version_full}}
    - require:
      - sls: esd.deploy_run.pillars_validated