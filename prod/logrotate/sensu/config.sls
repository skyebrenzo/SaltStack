{% from 'common/env_vars.sls' import stype %}

logrotate_config_sensu:
  file.managed:
    - name: /etc/logrotate.d/sensu
    - source: salt://logrotate/files/sensu.jinja
    - template: jinja
    - defaults:
        stype:  {{ stype }}
