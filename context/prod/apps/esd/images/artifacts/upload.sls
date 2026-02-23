# ===================================================================================
# Upload runtime artifacts to artifactory
#
# Create Zip archive esd_build.zip
#    Docker Image   - ServicesDockerfile, NginxDockerfile (to build the images)
#    Docker Compose - docker-compose.yaml (runtime for container)
#    nginx config   - nginx.conf
#
# Authors:
#   CFabri
#   Francisco Portillo
# ===================================================================================

{% from 'apps/esd/common/files/env_variables.jinja'        import host_esd_build_dir,dashboard_app_version,dashboard_app_build,env with context %}
{% from 'apps/esd/images/files/artifacts_vars.jinja'  import artifactory_user,artifactory_password with context %}

esd-images-artifacts-upload:
  cmd.run:
    - name: |
        zip -r esd_build.zip {{host_esd_build_dir}}/*.yaml {{host_esd_build_dir}}/nginx.conf {{host_esd_build_dir}}/NginxDockerfile {{host_esd_build_dir}}/ServicesDockerfile
        curl -X PUT --user '{{artifactory_user}}:{{artifactory_password}}' 'https://repo.symphony.com/artifactory/cip-local-dev/com/symphony/esdashboard/{{dashboard_app_version}}/{{dashboard_app_build}}/esd_build.zip' --data-binary @esd_build.zip