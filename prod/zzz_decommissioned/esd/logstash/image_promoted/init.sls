# Tags a build with 'current', to identify the most recent stable release.
#
# Usage:
# salt '<target_minion_name>' state.apply esd_build saltenv=<env> \
# pillar='{"key_1":"<VALUE_1>", "key_2":"<VALUE_2>"}'
#
# Mandatory pillars:
#   - esd_logstash_version   The esd_logstash version tag to be marked as 'current'
#   - docker_user            The docker username used to login into the docker registry.
#   - docker_password        The docker password used to login into the docker registry.
#
# Optional pillars:
#   - docker_registry   The docker registry to push/pull images to/from. Default: repo.symphony.com:6555
#   - docker_repo       The docker repository to push/pull images to/from. Default: es-local-dev-docker
#
# Authors:
#   Lauro Araujo < lauro.araujo@symphony.com >

include:
  - esd.docker_setup
  - esd.image_build.logged_in_registries
  - esd.logstash.image_promoted.image_tagged
