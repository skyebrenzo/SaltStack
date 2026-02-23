{% from 'apps/esd/common/files/env_variables.jinja'    import host_esd_build_dir with context %}
{% from 'apps/esd/common/files/docker_variables.jinja' import docker_registry, docker_repo with context %}
{% from 'apps/esd/common/files/env_variables.jinja'    import dashboard_app_version_full   with context %}


apps-esd-images-docker-image-absent:
  docker_image.absent:
    - images:
      - {{docker_registry}}/{{docker_repo}}/esd_nginx:{{dashboard_app_version_full}}
      - {{docker_registry}}/{{docker_repo}}/esd_java:{{dashboard_app_version_full}}
    - force: True

{{docker_registry}}/{{docker_repo}}/esd_nginx:
  docker_image.present:
    - build: {{host_esd_build_dir}}
    - dockerfile: NginxDockerfile
    - force: True
    - tag: {{dashboard_app_version_full}}

{{docker_registry}}/{{docker_repo}}/esd_java:
  docker_image.present:
    - build: {{host_esd_build_dir}}
    - dockerfile: ServicesDockerfile
    - force: True
    - tag: {{dashboard_app_version_full}}