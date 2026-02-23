{% set user = pillar['elk']['master']['logstash']['user'] %}
{% set group = pillar['elk']['master']['logstash']['group'] %}

elk_logstash_service_dead:
  service.dead:
    - name: logstash
    - enable: False

elk_logstash_pkill:
  cmd.run:
    - name: pkill -u logstash -KILL > /dev/null 2>&1 || exit 0
    - onlyif: pgrep -u logstash

elk_logstash_pkg_purged:
  pkg.removed:
    - name: logstash

elk_logstash_data_logstash_dir_absent:
  file.absent:
    - name: /data/logstash

elk_logstash_opt_logstash_dir_absent:
  file.absent:
    - name: /opt/logstash

# -------------------------------------------------------------------
# Fix the race condition makes group pre-exist, which will block 
# package install completely.
# -------------------------------------------------------------------
remove_logstash_user:
  user.absent:
    - name: {{ user }}

remove_logstash_group:
  group.absent:
    - name: {{ group }}