# ===================================================================================
# Do docker-compose start in the run directory
#
# Authors:
#   CFabri
#   Francisco Portillo
#
# https://docs.saltstack.com/en/2017.7/ref/modules/all/salt.modules.dockercompose.html
# ===================================================================================

{% from 'apps/esd/common/files/env_variables.jinja'    import host_esd_run_dir with context %}

include:
  - apps.esd.services.docker_compose.install

apps-esd-services-docker-compose-up:
  cmd.run:
    - name: salt-call dockercompose.up {{ host_esd_run_dir }} '[esd_nginx, esd_dashboard, esd_puller, esd_collector]'

# TODO - doesn't work
# https://docs.saltstack.com/en/2017.7/ref/modules/all/salt.modules.dockercompose.html#salt.modules.dockercompose.up
# State 'dockercompose.up' was not found in SLS 'apps.esd.services2.docker_compose.up'
#apps-esd-services-docker-compose-up:
#  dockercompose.up:
#    - service_names: esd_nginx, esd_dashboard, esd_puller, esd_collector
#    - path: {{ host_esd_run_dir }}
