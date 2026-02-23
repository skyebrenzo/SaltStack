# Salt minions typically do not enable path to util modules until a util module is found, and only
# on salt-minion startup. This module tests if util module paths are enabled on the salt-minion,
# and restarts salt-minion if path is not found.
#
# Usage: salt $MINION state.sls salt_minion.fix_util_module_imports saltenv=$SALTENV

test_salt_util_module_import:
  module.run:
    - name: certs_vault.get_cert_vault_path
    - cert_name: test
    - pod_name: a-dev-b

fix_util_imports_sync_modules_salt_minion:
  saltutil.sync_all:
    - refresh: True
    - onfail:
        - module: test_salt_util_module_import

fix_util_imports_restart_salt_minion:
  cmd.run:
    - name: service salt-minion restart
    - onfail:
        - module: test_salt_util_module_import
