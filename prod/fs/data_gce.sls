{% from 'common/env_vars.sls' import env,stype,os,hostname,domain with context %}

{% set device = '/dev/sdb' %}

fs_data_mkfs:
  cmd.run:
    - name: mkfs.xfs {{ device }}
    - unless: lsblk -f {{ device }} | egrep 'xfs|ext4|crypto_LUKS'

fs_data_mount:
  mount.mounted:
    - name: /data
    - device: {{ device }}
    - fstype: xfs
    - mkmnt: True
    - opts:
      - defaults

fs_data_chown:
  file.directory:
    - name: /data
    - user: root
    - group: root
    - dir_mode: 755



