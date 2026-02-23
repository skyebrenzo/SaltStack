# ===================================================================================
# This is the ES Dashboard deploy and run state.
#
# Authors:
#   CFabri
#   Francisco Portillo
# ===================================================================================

include:
  - infra.services.docker
  - apps.esd.services.docker_container
  - apps.esd.services.docker_image
  - apps.esd.services.docker_compose
