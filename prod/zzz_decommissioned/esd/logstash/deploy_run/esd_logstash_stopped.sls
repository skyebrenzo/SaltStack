# State to stop the ES Dashboard services - the whole application itself.
#
# Depends on state
# - esd.logstash.deploy_run.temp_dirs_created
# - esd.logstash.deploy_run.move_files
# This is a jinja template to be populated by variables from vars.jinja.
# These variables may have default values that can be overridden by passing the related pillars in the command line.
# Read the comments on vars.jinja for a detailed description on each one of them.
#
# Authors:
#   Francisco Portillo < fportillo@daitangroup.com >
#

# Jinja var import
{%
  from 'esd/logstash/vars.jinja' import
    esd_tmp_dir
    with context
%}

include:
  - esd.logstash.deploy_run.temp_dirs_created
  - esd.logstash.deploy_run.move_files

esd-logstash-stopped:
  cmd.run:
    - name: |
        cd {{ esd_tmp_dir }}/logstash
        docker-compose stop
        cd ~