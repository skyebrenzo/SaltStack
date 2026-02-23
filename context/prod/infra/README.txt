
* services

** versions
# all version information is here; there should be no version info in individual sls files - only in the master versions file
# the versions file should have defaults for each value and check pod_Defaults/pod config using an optimal idiom.

infra.common.versions.sls

** terraform

# install terraform on a salt master

salt-call state.apply infra.services.terraform saltenv=uat

** docker

# install docker engine and salt-docker python integrations on a salt minion
# the salt-docker python integrations allow salt to call docker

salt $MINION infra.services.docker

** salt

# Upgrade salt minion

salt $MINION infra.services.salt.minion

# Upgrade salt master

salt $MINION infra.services.salt.master
