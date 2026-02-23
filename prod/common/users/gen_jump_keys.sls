{% from 'common/env_vars.sls' import env,sroles,salt_data_dir %}
{% from 'common/users/inc.sls' import users,devops_users,devops_deputy_users %}


{% for user in users|list + devops_users|list + devops_deputy_users|list %}
{% set idx = loop.index|string %}

{% set user_id = user[0] %}
{% set user_gid = user[1] %}
{% set user_name = user[2] %}
{% set full_name = user[3] %}
{% set active_user = user[4] %}
{% set enable_jump_ssh = user[5] %}

{% set jump_keys_dir = salt_data_dir + '/_a_binaries/user_keys' %}

{% if enable_jump_ssh %}

common_users_gen_jump_key_{{ idx }}:
  cmd.run:
    - name: ssh-keygen -f {{ jump_keys_dir }}/{{ user_name }}_jump -C "{{ user_name }}_jump_key"
    - unless: test -e {{ jump_keys_dir }}/{{ user_name }}_jump

common_users_jump_key_public_perms_{{ idx }}:
  file.managed:
    - name: {{ jump_keys_dir }}/{{ user_name }}_jump.pub
    - user: centos
    - group: devops
    - mode:  664

common_users_jump_key_private_perms_{{ idx }}:
  file.managed:
    - name: {{ jump_keys_dir }}/{{ user_name }}_jump
    - user: centos
    - group: devops
    - mode:  660

{% endif %}

{% endfor %}

