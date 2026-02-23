# ===================================================================================
# Stop any running docker containers
#
# Authors:
#   CFabri
#
# salt-call docker_container.absent pillar="{'names':'esd_nginx'}" saltenv=dev
# ===================================================================================
{% from 'apps/esd/common/files/docker_variables.jinja' import docker_registry,docker_repo with context %}
{% from 'apps/esd/common/files/env_variables.jinja'    import host_esd_run_dir with context %}

apps_esd_services_docker_clean:
  docker_container.absent:
    - names:
      - esd_nginx
      - esd_dashboard
      - esd_puller
      - esd_collector
      - esd_logstash_logs
    - force: True
