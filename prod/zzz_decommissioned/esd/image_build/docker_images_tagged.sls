# State to tag the docker images built so we can push these images to Artifactory in a later state.
#
# We need to login to the registry so we can tag the images.
#
# This state depends on this state:
# - esd_build.docker_images_built
# - esd_build.logged_in_registry
#
# This is a jinja template to be populated by variables from vars.jinja.
# These variables may have default values that can be overridden by passing the related pillars in the command line.
# Read the comments on vars.jinja for a detailed description on each one of them.
#
# Authors:
#   Francisco Portillo < fportillo@daitangroup.com >
{%
  from 'esd/image_build/files/vars.jinja' import
    esd_temp_dir
    with context
%}

include:
  - esd.deploy_run.pillars_validated

esd-docker-images-tagged:
  cmd.run:
    - name: |
        cd {{esd_temp_dir}}
        bash docker_tag.sh
    - require:
      - sls: esd.deploy_run.pillars_validated