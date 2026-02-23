{% from 'common/env_vars.sls' import stype %}

perms_sftp_start:
  cmd.run:
    - name: echo "checking security perms:"" sftp"

{% if stype == 'sftp' or 'sftp' in stype %}

include:
    - sftp.dirs

{% endif %}

