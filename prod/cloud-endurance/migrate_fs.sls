## This state will help in mounting the new data volume and change the LUKS key to the new key

{% from 'common/env_vars.sls' import pod_config %}

{% set cryptsetup_pw = salt['pillar.get'](pod_config + ':src_disk_encryption_key', '') %}
{% set cryptsetup_pw = salt['grains.get']('src_cryptsetup_pw', cryptsetup_pw) %}

{% set device = '/dev/xvdf' %}
{% set mapper_name = 'data' %}
{% set mapper_dev = '/dev/mapper/data' %}
{% set mount_point = '/data' %}


# Find the current pod cryptsetup pw
{% set c_cryptsetup_pw = salt['pillar.get'](pod_config + ':disk_encryption_key', '') %}
{% set c_cryptsetup_pw = salt['grains.get']('cryptsetup_pw', c_cryptsetup_pw) %}


# state to open the device with the password
migrate_fs_cryptsetup_luks_open_data:
  cmd.run:
    - name: echo '{{ cryptsetup_pw }}' | cryptsetup luksOpen {{ device }} {{ mapper_name }}
    - onlyif: cryptsetup isLuks {{ device }}
    - unless: stat {{ mapper_dev }}
    - failhard: True


# create mount directory
migrate_fs_cryptsetup_mount_dir:
  file.directory:
    - name: {{ mount_point }}
    - dir_mode: 755

# Mount the volume to the directory
migrate_fs_cryptsetup_mount:
  mount.mounted:
    - name: {{ mount_point }}
    - device: {{ mapper_dev }}
    - fstype: ext4
    - mkmnt: True
    - persist: False
    - dump: 1
    - pass_num: 2
    - failhard: True

# Updating the file permissions
migrate_fs_cryptsetup_chown:
  file.directory:
    - name: {{ mount_point }}
    - dir_mode: 755

# Change the cryptkey to the new pod's default key.
migrate_fs_cryptsetup_luks_changepass:
  cmd.run:
    - name:  "{ echo '{{ cryptsetup_pw }}'; echo '{{ c_cryptsetup_pw }}'; echo '{{ c_cryptsetup_pw }}'; } | cryptsetup luksChangeKey {{ device }}"
    - onlyif: cryptsetup isLuks {{ device }}
    - failhard: True
