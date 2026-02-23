consul_uninstall_service:
  service.dead:
    - name: consul

consul_uninstall_pkg:
  cmd.run:
    - name: rm -rf /opt/consul/bin

consul_uninstall_data:
  cmd.run:
    - name: rm -rf /data/consul
