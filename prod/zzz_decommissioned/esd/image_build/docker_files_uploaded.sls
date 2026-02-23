# State to upload the ES Dashboard docker source files to Artifactory.
#
# Depends on Artifactory credentials have been passed in to work.
#
# The reason we do this is because:
# 1. as long as we have these source files, it's possible to recreate the docker images for the ES Dashboard application.
# 2. we need these files in order to pull and start the docker containers. They have the proper commands, mappings
#    for ports and volumes and links for the docker containers already correctly configured.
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
# - esd_build.docker_images_built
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
    artifactory_user,
    artifactory_password,
    dashboard_app_build,
    dashboard_app_version,
    esd_temp_dir
    with context
%}

include:
  - esd.deploy_run.pillars_validated

esd-docker-files-uploaded:
  cmd.run:
    - name: |
        zip -r esd_build.zip {{esd_temp_dir}}/*.yaml {{esd_temp_dir}}/nginx.conf {{esd_temp_dir}}/NginxDockerfile {{esd_temp_dir}}/ServicesDockerfile
        curl -X PUT --user '{{artifactory_user}}:{{artifactory_password}}' 'https://repo.symphony.com/artifactory/cip-local-dev/com/symphony/esdashboard/{{dashboard_app_version}}/{{dashboard_app_build}}/esd_build.zip' --data-binary @esd_build.zip
    - require:
      - sls: esd.deploy_run.pillars_validated