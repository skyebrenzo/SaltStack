# ===================================================================================
# Builds the images
#
# Authors:
#   CFabri
# ===================================================================================

include:
  - infra.services.docker
  - apps.esd.common.build_dir_delete
  - apps.esd.common.build_dir_create
  - apps.esd.common.container_dir_create
  - apps.esd.common.registries
  - apps.esd.images.docker_container
  - apps.esd.images.files.install
  - apps.esd.images.artifacts
  - apps.esd.images.docker_image

# docker
# install docker engine and docker compose
#  - esd.docker_setup

# create host_nginx_log_dir,host_esd_log_dir,/opt/esd
# create /tmp/esd_build
#  - esd.image_build.dirs_created

# install files from files
#  - esd.image_build.templates_processed

# install wget
#  - esd.image_build.wget_installed

# download artifacts from repo
#  - esd.image_build.artifacts_downloaded

# log into local docker repo
#  - esd.image_build.logged_in_registries

# docker compose
#  - esd.image_build.docker_images_built

# higher level
#  - esd.image_build.docker_files_uploaded
#  - esd.image_build.docker_images_tagged
#  - esd.image_build.docker_images_pushed
#  - esd.image_build.temp_files_erased

