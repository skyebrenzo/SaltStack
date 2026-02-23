# ===================================================================================
# State to install the docker-compose utility as officially documented.
#
# It additionally runs the docker-compose --version command to make sure docker-compose is properly working.
#
# Authors:
#   CFabri
#
# https://docs.saltstack.com/en/2017.7/ref/modules/all/salt.modules.dockercompose.html
# https://ask.openstack.org/en/question/110437/importerror-cannot-import-name-unrewindablebodyerror/
# ===================================================================================

# ===================================================================================
# Pull in version
# ===================================================================================

infra-services-docker-compose-install-py:
  pip.installed:
    - name: docker-compose
