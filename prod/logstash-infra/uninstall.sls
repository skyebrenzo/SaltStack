logstash_infra_uninstall_service_dead:
  service.dead:
    - name: logstash
    - enable: False

logstash_infra_uninstall_pkill:
  cmd.run:
    - name: pkill -u logstash -KILL > /dev/null 2>&1 || exit 0
    - onlyif: pgrep -u logstash

logstash_infra_uninstall_pkg_purged:
  pkg.removed:
    - name: logstash

logstash_infra_uninstall_data_logstash_dir_absent:
  file.absent:
    - name: /data/logstash

logstash_infra_uninstall_opt_logstash_dir_absent:
  file.absent:
    - name: /opt/logstash
