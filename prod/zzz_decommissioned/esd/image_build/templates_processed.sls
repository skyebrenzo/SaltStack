# State to process the templates from the 'files' directory. This is basically copying files from source locations to the locations specified
#
# This is a jinja template to be populated by variables from vars.jinja.
# These variables may have default values that can be overridden by passing the related pillars in the command line.
# Read the comments on vars.jinja for a detailed description on each one of them.
#
# Authors:
#   Francisco Portillo < fportillo@daitangroup.com >
#

# Jinja var import
{%
  from 'esd/image_build/files/vars.jinja' import
    esd_temp_dir
    with context
%}
{{esd_temp_dir}}/nginx.conf:
  file:
    - managed
    - source: salt://esd/image_build/files/nginx.conf
    - user: root
    - group: root
    - mode: 644
    - template: jinja

{{esd_temp_dir}}/ServicesDockerfile:
  file:
    - managed
    - source: salt://esd/image_build/files/ServicesDockerfile
    - user: root
    - group: root
    - mode: 644
    - template: jinja

{{esd_temp_dir}}/NginxDockerfile:
  file:
    - managed
    - source: salt://esd/image_build/files/NginxDockerfile
    - user: root
    - group: root
    - mode: 644
    - template: jinja

{{esd_temp_dir}}/docker-compose.yaml:
  file:
    - managed
    - source: salt://esd/image_build/files/docker-compose.yaml
    - user: root
    - group: root
    - mode: 644
    - template: jinja

{{esd_temp_dir}}/docker_tag.sh:
  file:
    - managed
    - source: salt://esd/image_build/files/docker_tag.sh
    - user: root
    - group: root
    - mode: 644
    - template: jinja