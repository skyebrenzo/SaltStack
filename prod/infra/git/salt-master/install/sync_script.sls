{# script to sync data directory and git -#}
{% from 'common/env_vars.sls' import stype -%}
{% if stype == 'salt-master' or 'salt-master' in stype %}

  {% from 'infra/git/common/inc.sls' import user,group -%}
  {%  set SYNC_FILENAME = 'push_secure_data_to_git.sh' %}
  {%  set SYNC_IDENTIFIER = 'GIT_SYNC_DATA' %}


ensure_dirs_exist:
  file.directory:
    - name: /data/bin
    - makedirs: True
    - user: {{ user }}
    - group: {{ group }}
    - recurse:
      - user
      - group

inf_git_sm_copy_sync_script:
  file.managed:
    - name: /data/bin/{{ SYNC_FILENAME }}
    - source: salt://infra/git/salt-master/files/{{ SYNC_FILENAME }}
    - user: {{ user }}
    - group: {{ group }}
    - mode: 0644
    - force: true

{#
# WARNING: DO NOT TURN ON  (see: ES-8957 and related salt master performance tickets)
#
# this script copies various files into /data/salt/_a_binaries
#
# THIS WILL SLOW DOWN SALT MASTERS!!!
#
#inf_git_sm_install_cron:
#  cron.present:
#    - name: sh /data/bin/{{ SYNC_FILENAME }}
#    - identifier: {{ SYNC_IDENTIFIER }}
#    - user: {{ user }}
#    - minute: 40
#}

{% endif -%}
