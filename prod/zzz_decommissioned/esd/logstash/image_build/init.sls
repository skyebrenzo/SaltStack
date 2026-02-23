# This is building the state of  ES Dashboard's Logstash Event Processing Stream Docker image
#
# Usage:
# salt '<target_minion_name>' state.apply esd_build saltenv=<env> \
# pillar='{"key_1":"<VALUE_1>", "key_2":"<VALUE_2>"}'
#
# pillars/params:
# all variables defined in esd_build/files/vars.jinja are mandatory.
#
# Authors:
#   Saurabh Garg < saurabh.garg@symphony.com >

include:
  - esd.docker_setup
  - esd.image_build.wget_installed
  - esd.logstash.image_build.temp_dirs_created
  - esd.image_build.logged_in_registries
  - esd.logstash.image_build.move_files
  - esd.logstash.image_build.docker_images_built
  - esd.logstash.image_build.docker_files_uploaded
  - esd.logstash.image_build.docker_images_pushed