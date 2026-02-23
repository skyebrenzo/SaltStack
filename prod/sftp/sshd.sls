{% from 'common/env_vars.sls' import stype %}

{% if stype == 'sftp' or 'sftp' in stype %}

sftp_sshd_conf:
  file.managed:
    - name: /etc/ssh/sshd_config
    - source: salt://sftp/files/sshd_config
    - mode: 0644

sftp_sshd:
  service.running:
    - name: sshd
    - enable: True
    - reload: True
    - watch:
      - file: /etc/ssh/sshd_config
{% endif %}
