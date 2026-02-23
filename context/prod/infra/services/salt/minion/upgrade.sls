
# ===================================================================================
# Pull in version
# var:
#    salt_repo_name
#    salt_minion_version
#
# newer version
# yum list available --disablerepo="*" --enablerepo="saltstack_7_2017.7" |grep salt-minion
# yum install --disablerepo="*" --enablerepo="saltstack_7_2017.7" salt-minion-2017.7.6-1.el7
# ===================================================================================
{% from 'infra/common/versions.sls' import salt_minion_version,salt_repo_name %}

salt_minion_upgrade_echo_version:
  cmd.run:
    - name: echo 'salt_minion_version' {{ salt_minion_version }}

# upgrades to requested salt-minion version
salt_minion_upgrade_package:
  pkg.installed:
    - name: salt-minion
    - fromrepo: {{ salt_repo_name }}
    - version: {{ salt_minion_version}}

# restarts minion by execution bash cmd in background
salt_minion_upgrade_restart:
  cmd:
    - run
    - name: |
        exec 0>&- # close stdin
        exec 1>&- # close stdout
        exec 2>&- # close stderr
        nohup /bin/sh -c 'salt-call --local service.restart salt-minion' &

# works but does not return....as expected
#salt_minion_upgrade_restart:
#  cmd:
#    - run
#    - name: systemctl restart salt-minion
