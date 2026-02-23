# usage: salt $host state.apply ngnix-proxy.remove_old_logs  pillar='{"days":"10"}' saltenv=$env

{% from 'nginx-proxy/inc.sls' import log_dirs %}
{% set days_old  = salt['pillar.get']('days', '10') %}

{% for dir in log_dirs %}
nginx_proxy_remove_old_logs_{{ dir }}:
  cmd.run:
    - name:  find {{ dir }} -type f -mtime +{{ days_old }}  -name '*log*' -print0 | xargs -r0 rm --
    - onlyif: test -d {{ dir }}
{% endfor %}
