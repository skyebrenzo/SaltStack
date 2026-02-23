# ===================================================================================
# Create run directory and install docker compose file in it
#
# Authors:
#   CFabri
#   Francisco Portillo
# ===================================================================================

{% from 'apps/esd/common/files/env_variables.jinja'    import host_esd_run_dir with context %}

include:
  - apps.esd.common.run_dir_delete
  - apps.esd.common.run_dir_create
  - apps.esd.common.container_dir_create

{{host_esd_run_dir}}/docker-compose.yaml:
  file:
    - managed
    - source: salt://apps/esd/services/files/docker-compose.yaml
    - user: root
    - group: root
    - mode: 644
    - template: jinja