{% from 'monitor/common/inc.sls' import sensu_enable -%}
{% if sensu_enable %}

include:
  - .gems.uninstall

kill_sensu_client_service:
  cmd.run:
    - name: systemctl kill sensu-client || exit 0

kill_stray_sensu_processes:
  cmd.run:
    - name: pkill -u sensu -KILL > /dev/null 2>&1 || exit 0
    - bg: True

kill_stray_sensu_sudoed_processes:
  cmd.run:
    - name: pkill -f gccapacity -KILL > /dev/null 2>&1 || exit 0
    - bg: True

erase_sensu_package:
  cmd.run:
    - name: yum -y erase sensu > /dev/null 2>&1 || exit 0

remove_pod_diagnostics:
  pkg.purged:
    - pkgs:
      - symphony-es-pod-diagnostics

erase_gem_packages:
  cmd.run:
    - name: rpm -qa | grep gem | xargs yum -y erase > /dev/null 2>&1 || exit 0

delete_old_sensu_directories_and_files:
  cmd.run:
    - name: rm -rf /opt/sensu /data/sensu/ /var/run/sensu /etc/sensu/

delete_old_ruby_dot_gem_root_directory:
  cmd.run:
    - name: rm -rf /root/.gem
{% endif %}