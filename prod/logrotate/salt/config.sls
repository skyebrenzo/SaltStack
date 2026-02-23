{% from 'common/env_vars.sls' import stype %}

logrotate_config_salt:
  file.managed:
    - name: /etc/logrotate.d/salt
    - source: salt://logrotate/files/salt.jinja
    - template: jinja
    - defaults:
        stype:  {{ stype }}
