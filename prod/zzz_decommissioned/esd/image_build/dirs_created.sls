# State to create the directory structure for the ES Dashboard application.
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
  from 'esd/image_build/files/vars.jinja' import
    host_esd_log_dir,
    host_nginx_log_dir,
    esd_temp_dir
    with context
%}

# Creates dirs that need to be available on the docker container host
esd-dirs-created:
  cmd.run:
    - name: |
        mkdir -vp {{ host_nginx_log_dir }}
        mkdir -vp {{ host_esd_log_dir }}
        mkdir -vp /opt/esd
        mkdir -vp {{esd_temp_dir}}
