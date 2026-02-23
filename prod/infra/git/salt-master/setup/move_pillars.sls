{% from 'common/env_vars.sls' import stype -%}
{% if stype == 'salt-master' or 'salt-master' in stype %}
{% from 'infra/git/common/inc.sls' import secure_data_location -%}
{% set time_date = salt['cmd.run']('date +%Y%m%d%H%M') %}

{# copy pillar dir #}
inf_git_sm_setup_pillar_dir:
  file.copy:
  - name: {{ secure_data_location }}/pillar
  - source: /srv/pillar
  - recurse: true
  - preserve: true

{# backup old pillar dir #}
inf_git_sm_move_pillar_dir:
  file.rename:
  - name: /srv/pillar-{{ time_date }}
  - source: /srv/pillar

{# link pillar dir #}
inf_git_sm_link_pillar_dir:
  file.symlink:
  - name: /srv/pillar
  - target: {{ secure_data_location }}/pillar
{%  endif -%}