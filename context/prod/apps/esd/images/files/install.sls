# ===================================================================================
# Copy files required to build the images from salt into local directory
#
# Authors:
#   CFabri
#   Francisco Portillo
#
# ===================================================================================

{% from 'apps/esd/common/files/env_variables.jinja'    import host_esd_build_dir with context %}

{{host_esd_build_dir}}/nginx.conf:
  file:
    - managed
    - source: salt://apps/esd/images/files/nginx.conf
    - user: root
    - group: root
    - mode: 644
    - template: jinja

{{host_esd_build_dir}}/ServicesDockerfile:
  file:
    - managed
    - source: salt://apps/esd/images/files/ServicesDockerfile
    - user: root
    - group: root
    - mode: 644
    - template: jinja

{{host_esd_build_dir}}/NginxDockerfile:
  file:
    - managed
    - source: salt://apps/esd/images/files/NginxDockerfile
    - user: root
    - group: root
    - mode: 644
    - template: jinja

{{host_esd_build_dir}}/docker-compose.yaml:
  file:
    - managed
    - source: salt://apps/esd/images/files/docker-compose.yaml
    - user: root
    - group: root
    - mode: 644
    - template: jinja

#{{host_esd_build_dir}}/docker_tag.sh:
#  file:
#    - managed
#    - source: salt://apps/esd/images/files/docker_tag.sh
#    - user: root
#    - group: root
#    - mode: 644
#    - template: jinja

# ===================================================================================
# Install some standard packages
# ===================================================================================
wget:
  pkg.installed