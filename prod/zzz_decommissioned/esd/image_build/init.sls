# This is the ES Dashboard Docker image building State
#
# Usage:
# salt '<target_minion_name>' state.apply esd_build saltenv=<env> \
# pillar='{"key_1":"<VALUE_1>", "key_2":"<VALUE_2>"}'
#
# pillars/params:
# all variables defined in esd_build/files/vars.jinja are mandatory.
#
# Authors:
#   Francisco Portillo < fportillo@daitangroup.com >

include:
  - esd.pillars.validate
  - esd.docker_setup
  - esd.image_build.dirs_created
  - esd.image_build.templates_processed
  - esd.image_build.wget_installed
  - esd.image_build.artifacts_downloaded
  - esd.image_build.logged_in_registries
  - esd.image_build.docker_images_built
  - esd.image_build.docker_files_uploaded
  - esd.image_build.docker_images_tagged
  - esd.image_build.docker_images_pushed
  - esd.image_build.temp_files_erased
