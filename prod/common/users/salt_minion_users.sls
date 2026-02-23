{% from 'common/env_vars.sls' import env %}
{% from 'common/users/inc.sls' import users %}

{% set home_dir = '/home' %}

{##############################################################################}
{# add users #}
{##############################################################################}

{% for user in users %}

{% set user_id = user[0] %}
{% set group_id = user[1] %}
{% set user_name = user[2] %}
{% set full_name = user[3] %}
{% set active_user = user[4] %}
{% set enable_jump_ssh = user[5] %}

{% if active_user %} #{

common_users_start_{{ user_name }}:
  cmd.run:
    - name: echo "salt minion user:"" {{ user_name }} / {{ user_id }}"

common_users_group_{{ user_name }}:
  group.present:
    - name: {{ user_name }}
    - gid: {{ user_id }}

common_users_{{ user_name }}:
  user.present:
    - name: {{ user_name }}
    - fullname: {{ full_name }}
    - shell: /bin/bash
    - home: /home/{{ user_name }}
    - uid: {{ user_id }}
    - gid: {{ group_id }}
    - groups:
        - {{ user_name }}

common_users_bash_profile_{{ user_name }}:
  file.managed:
    - name: /home/{{ user_name }}/.bash_profile
    - source: salt://common/files/bash_profile.jinja
    - user: {{ user_name }}
    - group: {{ user_name }}
    - replace: False

common_users_bashrc_{{ user_name }}:
  file.managed:
    - name: /home/{{ user_name }}/.bashrc
    - source: salt://common/files/bashrc.jinja
    - user: {{ user_name }}
    - group: {{ user_name }}
    - replace: False

{% else %}

common_users_not_active_{{ user_name }}:
  cmd.run:
    - name: echo "NOT ACTIVE:"" salt minion user:"" {{ user_name }} / {{ user_id }}"

common_users_remove_{{ user_name }}:
  user.absent:
    - name: {{ user_name }}

common_users_remove_group_{{ user_name }}:
  group.absent:
    - name: {{ user_name }}

{% endif %} #}

{% if enable_jump_ssh %} #{

common_users_ssh_dir_{{ user_name }}:
  file.directory:
    - name: /home/{{ user_name }}/.ssh
    - user: {{ user_name }}
    - group: {{ user_name }}
    - mode: 700

common_users_authorize_ssh_key_{{ user_name }}:
  ssh_auth.present:
    - name: {{ user_name }}
    - user: {{ user_name }}
    - source: salt://_a_binaries/user_keys/{{ user_name }}.pub

common_users_authorize_jump_key_{{ user_name }}:
  ssh_auth.present:
    - name: {{ user_name }}
    - user: {{ user_name }}
    - source: salt://_a_binaries/user_keys/{{ user_name }}_jump.pub

{% else %}

common_users_deauthorize_ssh_key_{{ user_name }}:
  ssh_auth.absent:
    - name: {{ user_name }}
    - user: {{ user_name }}
    - source: 4

common_users_deauthorize_jump_key_{{ user_name }}:
  ssh_auth.absent:
    - name: {{ user_name }}_jump_key
    - user: {{ user_name }}
    - source: salt://_a_binaries/user_keys/{{ user_name }}_jump.pub
 
{% endif %} #}

{% endfor %}

