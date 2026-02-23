# ===================================================================================
# Initialize docker state for ESD
# Authors:
#   CFabri
# ===================================================================================

include:
  - infra.services.docker
  - apps.esd.services.docker_container.stop

