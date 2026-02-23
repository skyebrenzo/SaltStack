remove_sensu_core:
  pkg.removed:
  - pkgs:
    - sensu
    - redhat-lsb

remove_sensu_directory:
  file.directory:
    - name: /etc/sensu
    - clean: True