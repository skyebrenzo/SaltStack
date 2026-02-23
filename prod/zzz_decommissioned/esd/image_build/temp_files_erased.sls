# State to erase temp files created during the ESD build state.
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
    esd_temp_dir
    with context
%}

esd-temp-files-erased:
  cmd.run:
    - name: |
        rm -rf {{ esd_temp_dir }}