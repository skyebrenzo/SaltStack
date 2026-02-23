{#
 # Description:
 #   This state installs Saltstack on the salt-minion
 #   - all current salt packages and deps are uninstalled
 #   - salt repo is pinned to specified major version
 #   - latest available minor version of salt-minion is installed
 #   - /tmp/install_clean_pinned_minion.sh is installed and used to manage the upgrade
 #   - see ./files/install_clean_pinned_minion.jinja for details
 #   - this state skips over salt-masters
-#}
{% from 'common/env_vars.sls' import env,pod_defaults,pod_config,user,group,stype %}

{% if stype == 'salt-master' or 'salt-master' in stype %}

salt_minion_install_clean_pinned_skip:
  cmd.run:
    - name: echo "skipping:"" instance is a salt master"

{% else %}

{# salt repo version - used to pin salt versions #}
{% set salt_repo_vers = salt['pillar.get'](pod_defaults + ':salt_repo_vers', '2018.3-1') %}

salt_minion_install_clean_pinned_echo1:
  cmd.run:
    - name: echo "salt_repo_vers:"" {{ salt_repo_vers }}"


salt_minion_install_clean_pinned_script:
  file.managed:
    - name: /tmp/install_clean_pinned_minion.sh
    - source: salt://salt_minion/files/install_clean_pinned_minion.jinja
    - template: jinja
    - user: {{ user }}
    - group: {{ group }}
    - mode: 750
    - defaults:
        salt_repo_vers: {{ salt_repo_vers }}

salt_minion_install_clean_pinned_async:
  cmd.run:
    - name: |
        echo '/tmp/install_clean_pinned_minion.sh > /tmp/install_clean_pinned_minion.out 2>&1' | at now + 1 minute
        echo '/usr/bin/salt-call --local service.restart salt-minion' | at now + 8 minutes
        echo '/usr/bin/salt-call state.sls salt_minion.dependencies saltenv={{ env }}' | at now + 10 minutes

{% endif %}
