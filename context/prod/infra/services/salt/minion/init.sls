# ===================================================================================
# Upgrade salt minion
# var:
#    salt_repo_name
#    salt_minion_version
# ===================================================================================
include:
  - infra.services.salt.repo
  - infra.services.salt.minion.upgrade