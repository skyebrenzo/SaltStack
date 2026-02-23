# ===================================================================================
# Salt Yum Repo on host
#
# This state installs a specific salt repo on the host with name $salt_repo_name
# Each Salt repo is defined by
# 1) Repo Server Version
# 2) Repo Version
#
# These Values are passed in from the versions.sls
# 1) salt_repo_releasever
# 2) salt_repo_version
#
# The salt repo name is an arbitrary name created by joining of the above two variables; the variable is created in versions.sls
# and passed in via salt_repo_name
#
# If the state runs successfully, it will set-up a yum repo on the host called $salt_repo_name
# It will then be possible to install packages from that salt repo
#
# Example:
# If the following variables are set...
# 1) salt_repo_releasever   = 7
# 2) salt_repo_version      = 2017.7
# 3) salt_repo_name         = saltstack_7_2017.7
#
# Execute this state...to set up the repo on some host...
#
# salt $MINION infra.services.salt.repo saltenv=prod
#
# Check that the repo has been correctly set-up
#  salt $MINION cmd.run "more /etc/yum.repos.d/saltstack_7_2017.7.repo"
#
# Check that the repo is defined...u should see a repo called saltstack_7_2017.7
#  salt $MINION cmd.run "yum repolist"
#
# Confirm that show duplicates now shows packages from this new repo
#  salt $MINION cmd.run "yum list --show-duplicates   |grep salt"
#
# Details:
# more /etc/yum.repos.d/saltstack_7_2017.7.repo
# [saltstack_7_2017.7]
# dist=precise
# name=Salt Repo releasever = 7 salt_repo_app_version=2017.7
# file=/etc/yum.repos.d/saltstack_7_2017.7
# gpgcheck=1
# key_url=https://repo.saltstack.com/yum/redhat/7/x86_64/2017.7/SALTSTACK-GPG-KEY.pub
# enabled=1
# baseurl=https://repo.saltstack.com/yum/redhat/7/x86_64/2017.7
#
# confirm gpg key - but the following in a browser; should return public key
# https://repo.saltstack.com/yum/redhat/7/x86_64/2017.7/SALTSTACK-GPG-KEY.pub
# ===================================================================================
{% from 'infra/common/versions.sls' import salt_repo_releasever,salt_repo_version, salt_repo_name  %}

salt_repo_upgrade_echo_releasever:
  cmd.run:
    - name: echo 'salt_repo_releasever' {{ salt_repo_releasever }}

salt_repo_upgrade_echo_repo_version:
  cmd.run:
    - name: echo 'salt_repo_version' {{ salt_repo_version }}

salt_repo_name:
  cmd.run:
    - name: echo 'salt_repo_name' {{ salt_repo_name }}

# TODO - extract the SO into a variable
salt_repo_managed_version:
  pkgrepo.managed:
    - humanname: Salt Repo releasever = {{ salt_repo_releasever}} version = {{salt_repo_version}}
    - name: {{ salt_repo_name }}
    - baseurl: https://repo.saltstack.com/yum/redhat/{{ salt_repo_releasever}}/x86_64/{{salt_repo_version}}
    - dist: precise
    - file: /etc/yum.repos.d/{{ salt_repo_name }}
    - gpgcheck: 1
    - key_url: https://repo.saltstack.com/yum/redhat/{{ salt_repo_releasever}}/x86_64/{{salt_repo_version}}/SALTSTACK-GPG-KEY.pub
