# State to pull the ES Dashboard docker images from the docker registry
#
# There are two main images:
# 1. nginx proxy image
# 2. centos7 + jdk8 images shared by the dashboardapp, puller and collector services.
#
# This state depends on these states, in this same order:
# - esd_deploy.logged_in_registry
#
# This is a jinja template to be populated by variables from vars.jinja.
# These variables may have default values that can be overridden by passing the related pillars in the command line.
# Read the comments on vars.jinja for a detailed description on each one of them.
#
# Authors:
#   Francisco Portillo < fportillo@daitangroup.com >
#
{%
  from 'esd/deploy_run/files/vars.jinja' import
    dashboard_app_version_full,
    docker_registry,
    docker_repo,
    with context
%}

include:
  - esd.deploy_run.pillars_validated

esd-docker-images-pulled:
  cmd.run:
    - name: |
        docker pull {{docker_registry}}/{{docker_repo}}/esd_nginx:{{dashboard_app_version_full}}
        docker pull {{docker_registry}}/{{docker_repo}}/esd_java:{{dashboard_app_version_full}}
    - require:
      - sls: esd.deploy_run.pillars_validated