# State to stop the ES Dashboard services - the whole application itself.
#
# Depends on state
# - esd_deploy.dirs_created
# - esd_deploy.templates_processed
#
# This is a jinja template to be populated by variables from vars.jinja.
# These variables may have default values that can be overridden by passing the related pillars in the command line.
# Read the comments on vars.jinja for a detailed description on each one of them.
#
# Authors:
#   Francisco Portillo < fportillo@daitangroup.com >
#

# Jinja var import
{%
  from 'esd/deploy_run/files/vars.jinja' import
    esd_temp_dir
    with context
%}

include:
  - esd.image_build.dirs_created
  - esd.deploy_run.templates_processed

esd-dashboard-stopped:
  cmd.run:
    - name: |
        cd {{ esd_temp_dir }}
        docker-compose stop
        cd ~
        rm -rf {{ esd_temp_dir }}