# State to login into repo.symphony.com Docker registry.
#
# We need to login to the registry so we can pull the artifacts after the image building is complete.
#
# This state depends on these states, in this same order:
# - esd_build.dirs_created
# - esd_build.wget_installed
# - esd_build.pip_installed
# - esd_build.docker_engine_installed
# - esd_build.docker_compose_installed
# - esd_build.templates_processed
# - esd_build.artifacts_downloaded
# - esd_build.docker_images_built
# - esd_build.docker_files_uploaded
#
# This is a jinja template to be populated by variables from vars.jinja.
# These variables may have default values that can be overridden by passing the related pillars in the command line.
# Read the comments on vars.jinja for a detailed description on each one of them.
#
# Authors:
#   Francisco Portillo < fportillo@daitangroup.com >
{%
  from 'esd/image_build/files/vars.jinja' import
    docker_user,
    docker_password,
    docker_registry
    with context
%}
esd-logged-in-registry:
  cmd.run:
    - name: |
        docker login -u '{{docker_user}}' -p '{{docker_password}}' {{docker_registry}}
        docker login -u '{{docker_user}}' -p '{{docker_password}}' infra-repo-dev.symphony.com:6555