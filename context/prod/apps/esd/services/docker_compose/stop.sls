# ===================================================================================
# Do docker-compose stop in the run directory
#
# Authors:
#   Francisco Portillo
#   CFabri
# ===================================================================================

{% from 'apps/esd/common/files/env_variables.jinja'    import host_esd_run_dir with context %}

include:
  - apps.esd.services.docker_compose.install

apps-esd-services-docker-compose-up:
  cmd.run:
    - name: salt-call dockercompose.stop {{ host_esd_run_dir }} '[esd_nginx, esd_dashboard, esd_puller, esd_collector]'

# TODO -
#apps-esd-services-docker-compose-stop:
#  dockercompose.stop
#    - names: esd_nginx, esd_dashboard, esd_puller, esd_collector
#    - path: {{ host_esd_run_dir }}
