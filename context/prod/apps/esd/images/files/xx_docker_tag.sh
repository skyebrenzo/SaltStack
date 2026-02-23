#!/bin/bash

# NO LONGER USED.  SALT-DOCKER STATES DO THIS NOW

{% from 'apps/esd/common/files/docker_variables.jinja' import docker_registry, docker_repo with context %}
{% from 'apps/esd/common/files/env_variables.jinja'    import dashboard_app_version_full  with context %}

#
# Script to automatically tag docker images built for the ES Dashboard Application.
#
# As docker does not provide an utility to query the image id given a REPOSITORY TAG
# this is the way we are doing to tag the ES Dashboard images we want.
#
# depends on:
# - docker engine installed
# - docker login have been performed successfully into {{docker_registry}}
#
# This is a jinja template to be populated by variables from vars.jinja.
# These variables may have default values that can be overridden by passing the related pillars in the command line.
# Read the comments on vars.jinja for a detailed description on each one of them.
#
# author: Francisco Portillo <fportillo@daitangroup.com>
#


################################################################################
# Functions                                                                    #
################################################################################
esdTag() {
  local containerName=$1
  local image=$(docker images | grep ${containerName} | grep {{dashboard_app_version_full}} | awk '{print $3}' | uniq)
  docker tag ${image} "{{docker_registry}}/es-local-dev-docker/$containerName:{{dashboard_app_version_full}}"
  result=$?
  if [[ ${result} != "0" ]]; then
    echo "Error tagging $containerName:{{dashboard_app_version_full}}"
    exit 1
  fi
  echo "Successfully tagged $containerName:{{dashboard_app_version_full}}"
}

################################################################################
# Main                                                                         #
################################################################################
esdTag esd_nginx
esdTag esd_java

exit 0