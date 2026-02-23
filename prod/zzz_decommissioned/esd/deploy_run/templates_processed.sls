# State to process the templates from the 'files' directory.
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
{{esd_temp_dir}}/docker-compose.yaml:
  file:
    - managed
    - source: salt://esd/deploy_run/files/docker-compose.yaml
    - user: root
    - group: root
    - mode: 644
    - template: jinja