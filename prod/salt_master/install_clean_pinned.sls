{#
 # Description:
 #   This state installs Saltstack on the salt-master
 #   - all current salt packages and deps are uninstalled
 #   - salt repo is pinned to specified major version
 #   - latest available minor version of salt-master is installed
 #   - /tmp/install_clean_pinned_master.sh is installed and used to manage the upgrade
 #   - see ./files/install_clean_pinned_master.jinja for details
 #   - this state only runs on salt-masters
-#}
{% from 'common/env_vars.sls' import env,pod_defaults,pod_config,user,group,stype %}

{% if stype == 'salt-master' or 'salt-master' in stype %}

{# salt repo version - used to pin salt versions #}
{% set salt_repo_vers = salt['pillar.get'](pod_defaults + ':salt_repo_vers', '2018.3-1') %}

net.core.rmem_max:
  sysctl:
    - present
    - value: 16777216

net.core.wmem_max:
  sysctl:
    - present
    - value: 16777216

net.ipv4.tcp_rmem:
  sysctl:
    - present
    - value: 4096 87380 16777216

net.ipv4.tcp_wmem:
  sysctl:
    - present
    - value: 4096 87380 16777216

salt_master_install_clean_pinned_echo1:
  cmd.run:
    - name: echo "salt_repo_vers:"" {{ salt_repo_vers }}"

render_repo_file:
  file.managed:
    - name: /etc/yum.repos.d/saltstack.repo
    - source: salt://salt_master/files/salt-repo.jinja
    - template: jinja
    - user: {{ user }}
    - defaults:
        salt_repo_vers: {{ salt_repo_vers }}

salt_master_install_clean_pinned_script:
  file.managed:
    - name: /tmp/install_clean_pinned_master.sh
    - source: salt://salt_master/files/install_clean_pinned_master.jinja
    - template: jinja
    - user: {{ user }}
    - group: {{ group }}
    - mode: 750
    - defaults:
        salt_repo_vers: {{ salt_repo_vers }}

salt_master_install_clean_pinned_async:
  cmd.run:
    - name: |
        echo '/usr/bin/salt-call --local service.restart salt-minion' | at now + 8 minutes
        echo '/usr/bin/salt-call --local service.restart salt-master' | at now + 5 minutes
        echo '/tmp/install_clean_pinned_master.sh > /tmp/install_clean_pinned_master.out 2>&1' | at now + 1 minute

{% else %}

salt_master_install_clean_pinned_skip:
  cmd.run:
    - name: echo "skipping:"" instance is not a salt master"

{% endif %}
