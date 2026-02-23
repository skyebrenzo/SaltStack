telegraf_directory_clean:
  file.directory:
    - name: /etc/telegraf/telegraf.d
    - clean: True
