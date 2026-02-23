{% from 'common/env_vars.sls' import stype,public_pod %}

{% if ( stype == 'sftp' or 'sftp' in stype ) and not public_pod %}

include:
  - sftp.users
  - sftp.dirs
  - sftp.sudoers
  - sftp.sshd
  - sftp.logrotate
  - sftp.rsyslog
  - fail2ban
  - wenger
  - mongo.install

{% endif %}
