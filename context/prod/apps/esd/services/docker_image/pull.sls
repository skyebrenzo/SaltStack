# ===================================================================================
# Pull the ES Dashboard docker images from the docker registry
#
# Download images from the repo
#
# There are two main images:
# 1. nginx proxy image
# 2. centos7 + jdk8 images shared by the dashboardapp, puller and collector services.
#
# Authors:
#   CFabri
# ===================================================================================
{% from 'apps/esd/common/files/docker_variables.jinja'  import docker_registry, docker_repo with context %}
{% from 'apps/esd/common/files/env_variables.jinja'     import dashboard_app_version_full   with context %}

apps-esd-services-docker-esd-ngnix-echo-image-tag:
  cmd.run:
    - name: echo 'image tag ' {{docker_registry}}/{{docker_repo}}/esd_nginx:{{dashboard_app_version_full}}

apps-esd-services-docker-esd-java-echo-image-tag:
  cmd.run:
    - name: echo 'image tag ' {{docker_registry}}/{{docker_repo}}/esd_java:{{dashboard_app_version_full}}

apps-esd-services-docker-esd-ngnix-pull:
  docker_image.present:
    - name: {{docker_registry}}/{{docker_repo}}/esd_nginx:{{dashboard_app_version_full}}
    - force: True

apps-esd-services-docker-esd-java-pull:
  docker_image.present:
    - name: {{docker_registry}}/{{docker_repo}}/esd_java:{{dashboard_app_version_full}}
    - force: True
