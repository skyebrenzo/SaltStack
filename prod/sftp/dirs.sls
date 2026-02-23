{% from 'common/env_vars.sls' import user,group,stype with context %}

{% if stype == 'sftp' or 'sftp' in stype %}

  {% for dir in ['/data', '/data/sftp'] %}
    {{ dir }}:
      file.directory:
        - user: root
        - group: root
        - dir_mode: 0755
        - makedirs: True
  {% endfor %}

  {% for dir in ['/data/sftp/log', '/data/sftp/dev'] %}
    {{ dir }}:
      file.directory:
        - user: root
        - group: sftponly
        - dir_mode: 0750
  {% endfor %}

  {% for dir in ['/data/sftp/retention', '/data/sftp/retention/tmp'] %}
    {{ dir }}:
      file.directory:
        - user: SymphonyRetentionAPP
        - group: sftponly
        - dir_mode: 2770
        - recurse:
          - group
        
     # Hack to fix the bug in salt file.directory state, TODO: Remove after salt upgrade.
    {{ dir | replace("/","_") }}_cmd_run:
      cmd.run:
        - name: chmod g+w {{ dir }}
  {% endfor %}

{% endif %}

