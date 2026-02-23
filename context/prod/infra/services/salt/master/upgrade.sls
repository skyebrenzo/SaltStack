
# ===================================================================================
# Pull in version
# ===================================================================================
{% from 'infra/common/versions.sls' import salt_master_version %}


salt_master_upgrade_echo_version:
  cmd.run:
    - name: echo 'salt_master_version' {{ salt_master_version }}

salt_master_upgrade_package:
  pkg.installed:
    - name: salt-master
    - fromrepo: saltstack
    - version: {{ salt_master_version}}

salt_master_upgrade_restart:
  service.restart:
    - name: salt-master

