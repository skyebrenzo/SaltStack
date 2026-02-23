# State to login into repo.symphony.com Docker registry.
#
# We need to login to the registry so we can pull the images we need.
#
# This is a jinja template to be populated by variables from vars.jinja.
# These variables may have default values that can be overridden by passing the related pillars in the command line.
# Read the comments on vars.jinja for a detailed description on each one of them.
#
# Authors:
#   Francisco Portillo < fportillo@daitangroup.com >
{%
  from 'esd/deploy_run/files/vars.jinja' import
    docker_user,
    docker_password,
    docker_registry
    with context
%}
esd-logged-in-registry:
  cmd.run:
    - name: |
        docker login -u '{{docker_user}}' -p '{{docker_password}}' {{docker_registry}}