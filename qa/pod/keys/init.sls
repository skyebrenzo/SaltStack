{% from 'common/env_vars.sls' import salt_data_dir %}
{% from 'cloud/inc.sls' import client_short,client_group,
                               pod_env,pod_type,pod_name,
                               pod_region,pod_logical_region,pod_instance,
                               pod_name_underscores,
                               repo_user,repo_group %}

{% set keys_dir = salt_data_dir + '/_a_binaries/keys' %}

pod_keys_dir:
  file.directory:
    - name: {{ keys_dir }}
    - user: {{ repo_user }}
    - group: {{ repo_group }}
    - mode: 770

pod_keys_centos_keygen:
  cmd.run:
    - name: ssh-keygen -f {{ keys_dir }}/{{ pod_name }}-centos-rsa
    - unless: test -e {{ keys_dir }}/{{ pod_name }}-centos-rsa

pod_keys_hadoop_keygen:
  cmd.run:
    - name: ssh-keygen -f {{ keys_dir }}/{{ pod_name }}-hadoop-rsa
    - unless: test -e {{ keys_dir }}/{{ pod_name }}-hadoop-rsa

pod_keys_hbase_keygen:
  cmd.run:
    - name: ssh-keygen -f {{ keys_dir }}/{{ pod_name }}-hbase-rsa
    - unless: test -e {{ keys_dir }}/{{ pod_name }}-hbase-rsa

pod_keys_dir_perms_chown:
  cmd.run:
    - name: chown -R {{ repo_user }}.{{ repo_group }} {{ keys_dir }}

pod_keys_dir_perms_chmod:
  cmd.run:
    - name: chmod 660 {{ keys_dir }}/*

pod_keys_dir_perms_chmod_pub:
  cmd.run:
    - name: chmod 664 {{ keys_dir }}/*.pub

