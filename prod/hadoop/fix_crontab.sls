{% from 'common/env_vars.sls' import env,stype %}

{% if stype == 'hmaster' or 'hmaster' in stype %}

hbase_crontab:
  file.replace:
    - name: /etc/crontab
    - pattern: ^.* /data/bin/hbase_backup.sh .*$
    - repl: '#'

{% endif %}

