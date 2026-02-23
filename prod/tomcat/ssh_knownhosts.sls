{% from 'common/env_vars.sls' import hostname,domain,allinone,allinone_ha -%}

{% set user = 'tomcat' %}
{% set group = 'tomcat' %}

{% set sftp_host = hostname %}
{% set sftp_host =  sftp_host.replace("-aha2", "-aha1") %}
{% set sftp_host =  sftp_host.replace("-aha3", "-aha1") %}

tomcat_ssh_dir:
  file.directory:
    - name: ~{{ user }}/.ssh
    - user: {{ user }}
    - group: {{ group }}
    - dir_mode: 700
    - file_mode: 600
    - recurse:
        - user
        - group
        - mode

tomcat_ssh_knownhosts:
  cmd.run:
    - name: ssh-keyscan {{ sftp_host }} > ~{{ user }}/.ssh/known_hosts
    - runas: {{ user }}

tomcat_ssh_knownhosts_perm:
  cmd.run:
    - name: chmod 600 ~{{ user }}/.ssh/known_hosts

