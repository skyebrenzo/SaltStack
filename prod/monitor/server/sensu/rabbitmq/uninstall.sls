remove_rabbitmq:
  pkg.removed:
  - pkgs:
    - rabbitmq-server
    - socat

remove_rabbitmq_directory:
  file.directory:
    - name: /etc/rabbitmq
    - clean: True

kill_stray_rabbit_server_processes:
  cmd.run:
    - name: pkill -u rabbitmq -KILL > /dev/null 2>&1 || exit 0
    - bg: True