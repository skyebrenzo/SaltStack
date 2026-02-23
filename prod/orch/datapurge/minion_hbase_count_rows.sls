{# Count hbase tables of a minion #}
{% set current_path = salt['environ.get']('PATH', '/bin:/usr/bin') %}
hbase_count:
  cmd.run:
    - name: /data/bin/hbcmd.py tables --count-tables --namespace default | grep -e count -e row | grep -v "Current count" | sed -e 's/ row(s).*$//' | sed -e "s/^count 'default:\(.*\)'.*$/\1/" | paste -d":" - -
    - runas: hbase
    - env:
      - PATH: {{ [current_path, '/opt/hbase/bin']|join(':') }}
