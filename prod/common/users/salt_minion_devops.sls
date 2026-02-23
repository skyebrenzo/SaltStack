{% from 'common/env_vars.sls' import env %}
{% from 'common/users/inc.sls' import devops_users,devops_deputy_users,gid_devops %}

{% set home_dir = '/home' %}

{##############################################################################}
{# add users #}
{##############################################################################}

{% set users = devops_users|list + devops_deputy_users|list %}

{% for user in users %}

{% set user_id = user[0] %}
{% set user_gid = user[1] %}
{% set user_name = user[2] %}
{% set full_name = user[3] %}
{% set active_user = user[4] %}
{% set enable_jump_ssh = user[5] %}

{% if active_user %} #{

common_users_devops_start_{{ user_name }}:
  cmd.run:
    - name: echo "salt minion user:"" {{ user_name }} / {{ user_id }}"

common_users_devops_group_{{ user_name }}:
  group.present:
    - name: {{ user_name }}
    - gid: {{ user_id }}

common_users_devops_{{ user_name }}:
  user.present:
    - name: {{ user_name }}
    - fullname: {{ full_name }}
    - shell: /bin/bash
    - home: /home/{{ user_name }}
    - uid: {{ user_id }}
    - gid: {{ user_gid }}
    - groups:
        - {{ user_name }}

common_users_devops_bash_profile_{{ user_name }}:
  file.managed:
    - name: /home/{{ user_name }}/.bash_profile
    - source: salt://common/files/bash_profile.jinja
    - user: {{ user_name }}
    - group: {{ user_name }}
    - replace: False

common_users_devops_bashrc_{{ user_name }}:
  file.managed:
    - name: /home/{{ user_name }}/.bashrc
    - source: salt://common/files/bashrc.jinja
    - user: {{ user_name }}
    - group: {{ user_name }}
    - replace: False

{% else %}

common_users_devops_not_active_{{ user_name }}:
  cmd.run:
    - name: echo "NOT ACTIVE:"" salt minion user:"" {{ user_name }} / {{ user_id }}"

common_users_devops_remove_{{ user_name }}:
  user.absent:
    - name: {{ user_name }}

common_users_devops_remove_group_{{ user_name }}:
  group.absent:
    - name: {{ user_name }}

{% endif %} #}

{% if enable_jump_ssh %} #{

common_users_devops_ssh_dir_{{ user_name }}:
  file.directory:
    - name: /home/{{ user_name }}/.ssh
    - user: {{ user_name }}
    - group: {{ user_name }}
    - mode: 700

common_users_devops_authorize_ssh_key_{{ user_name }}:
  ssh_auth.present:
    - name: {{ user_name }}
    - user: {{ user_name }}
    - source: salt://_a_binaries/user_keys/{{ user_name }}.pub

common_users_devops_authorize_jump_key_{{ user_name }}:
  ssh_auth.present:
    - name: {{ user_name }}
    - user: {{ user_name }}
    - source: salt://_a_binaries/user_keys/{{ user_name }}_jump.pub

{% else %}

common_users_deauthorize_ssh_key_{{ user_name }}:
  ssh_auth.absent:
    - name: {{ user_name }}
    - user: {{ user_name }}
    - source: salt://_a_binaries/user_keys/{{ user_name }}.pub

common_users_deauthorize_jump_key_{{ user_name }}:
  ssh_auth.absent:
    - name: {{ user_name }}
    - user: {{ user_name }}
    - source: salt://_a_binaries/user_keys/{{ user_name }}_jump.pub

{% endif %} #}

{% endfor %}


{##############################################################################}
{# add devops deputy users to devops group #}
{##############################################################################}

common_users_add_deputy_to_devops_group:
  group.present:
    - name: devops
    - gid: {{ gid_devops }}
    - addusers:
{% for user in devops_deputy_users %}
{% set user_name = user[2] %}
{% set active_user = user[4] %}
{% if active_user %}
      - {{ user_name }}
{% endif %}
{% endfor %}

