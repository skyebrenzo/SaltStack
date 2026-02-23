# ===================================================================================
# State to push the docker images built to the docker registry
#
# There are two main images:
# 1. nginx proxy image
# 2. centos7 + jdk8 images shared by the dashboardapp, puller and collector services.
#
# Authors:
#   Francisco Portillo < fportillo@daitangroup.com >
#   CFabri
# ===================================================================================

{% from 'apps/esd/common/files/docker_variables.jinja' import docker_registry, docker_repo with context %}
{% from 'apps/esd/common/files/env_variables.jinja'    import dashboard_app_version_full   with context %}

# TODO - salt-docker cmd does not work - CF
# salt-call docker.push repo.symphony.com:6555/es-local-dev-docker/esd_nginx:1.0.4-217
#apps-esd-images-docker-esd-nginx-push:
#  dockermod.push:
#    - image: {{docker_registry}}/{{docker_repo}}/esd_nginx:{{dashboard_app_version_full}}

#apps-esd-images-docker-esd-java-push:
#  dockermod.push:
#    - image: {{docker_registry}}/{{docker_repo}}/esd_java:{{dashboard_app_version_full}}

esd-docker-images-pushed:
  cmd.run:
    - name: |
        docker push {{docker_registry}}/{{docker_repo}}/esd_nginx:{{dashboard_app_version_full}}
        docker push {{docker_registry}}/{{docker_repo}}/esd_java:{{dashboard_app_version_full}}
