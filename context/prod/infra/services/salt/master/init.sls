# ===================================================================================
# Upgrade salt master
# var:
#    salt_repo_version
#    salt_master_version
# ===================================================================================
include:
  - infra.services.salt.repo
  - infra.services.salt.master.upgrade