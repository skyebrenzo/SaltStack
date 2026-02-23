# ===================================================================================
# Docker login into remote registry in repo.symphony.com; used by pull.sls
#
# Authors:
#   CFabri
# ===================================================================================


# TODO - A1 - this works as salt-call but not as salt module call
apps-esd-common-registries-artifactory-login:
  cmd.run:
    - name: salt-call docker.login

# TODO - A1 - does not work
#apps-esd-common-registries-artifactory-login:
#  docker.login
