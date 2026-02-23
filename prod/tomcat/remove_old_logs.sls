# usage: salt $host state.apply tomcat.remove_old_logs  pillar='{"days":"60"}' saltenv=$env

{% set tomcat_log_dir = '/data/tomcat/logs' %}
{% set days_old  = salt['pillar.get']('days', '180') %}

tomcat_remove_old_logs:
  cmd.run:
    - name:  find {{ tomcat_log_dir }} -type f -mtime +{{ days_old }} -name '*log*'  | grep -v audit |  xargs rm -f
    - onlyif: test -d {{ tomcat_log_dir }}
