# State to erase temp files created during the ESD build state.
#
# This is a jinja template to be populated by variables from vars.jinja.
# These variables may have default values that can be overridden by passing the related pillars in the command line.
# Read the comments on vars.jinja for a detailed description on each one of them.
#
# Authors:
#   Francisco Portillo < fportillo@daitangroup.com >
#

{% from 'apps/esd/common/files/env_variables.jinja'    import host_esd_build_dir with context %}

apps-esd-common-build-dir-delete:
  file.absent:
    - name:  {{ host_esd_build_dir }}
