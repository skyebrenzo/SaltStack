# This is the ES Dashboard deploy and run state.
#
# Usage:
# salt '<target_minion_name>' state.apply esd_build saltenv=<env> \
# pillar='{"key_1":"<VALUE_1>", "key_2":"<VALUE_2>"}'
#
# pillars/params:
# all variables defined in esd_deploy/files/vars.jinja are mandatory.
#
# Authors:
#   Francisco Portillo < fportillo@daitangroup.com >

include:
  - esd.docker_setup
  - esd.deploy_run.logged_in_registry
  - esd.deploy_run.docker_images_cleaned
  - esd.deploy_run.docker_images_pulled
  - esd.deploy_run.dashboard_started
  - esd.image_build.temp_files_erased
