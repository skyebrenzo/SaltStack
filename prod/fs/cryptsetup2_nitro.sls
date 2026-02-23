{% from 'common/env_vars.sls' import env,pod_name,pod_config,pod_defaults %}

{% set fsdevs = salt['grains.get']('fs_devices') %}
{% if fsdevs is not defined or fsdevs == '' %}
{% set fsdevs = salt['pillar.get'](pod_config + ':' + 'fs_devices') %}
{% endif %}
{% if fsdevs is not defined or fsdevs == '' %}
{% set fsdevs = salt['pillar.get'](pod_defaults + ':' + 'fs_devices') %}
{% endif -%}
{% if fsdevs is not defined or fsdevs == '' %}
{% set fsdevs = [{'device': '/dev/nvme2n1',
                  'mapper_name': 'data',
                  'mapper_dev': '/dev/mapper/data',
                  'mount_point': '/data'},
                  {'device': '/dev/nvme1n1',
                  'mapper_name': 'data2',
                  'mapper_dev': '/dev/mapper/data2',
                  'mount_point': '/data2'},
                  {'device': '/dev/nvme3n1',
                  'mapper_name': 'data3',
                  'mapper_dev': '/dev/mapper/data3',
                  'mount_point': '/data3'}
                ] %}
{% endif %}

{% set cryptsetup_pw = salt['pillar.get'](pod_config + ':disk_encryption_key', '') %}
{% set cryptsetup_pw = salt['grains.get']('cryptsetup_pw', cryptsetup_pw) %}

{% if cryptsetup_pw == '' %}
fs_cryptsetup_cryptsetup_pw_not_defined:
  test.fail_without_changes:
    - name: 'disk_encryption_key not found in cryptsetup or pod pillar. Also, be sure pod_name grain is set correctly'
    - failhard: True
{% endif %}

{% if grains['osrelease'] == '6.5' %}
{%  set cryptsetup_pkg = 'cryptsetup-luks' %}
{% else %}
{%  set cryptsetup_pkg = 'cryptsetup' %}
{% endif %}

fs_cryptsetup:
  pkg.installed:
    - name: {{ cryptsetup_pkg }}

fs_device_mapper:
  pkg.latest:
    - name: device-mapper

{% for fd in fsdevs %}

{% set idx = loop.index|string -%}
{% set device = fd['device'] %}
{% set mapper_name = fd['mapper_name'] %}
{% set mapper_dev = fd['mapper_dev'] %}
{% set mount_point = fd['mount_point'] %}

fs_cryptsetup_test_device_{{ idx }}:
  cmd.run:
    - name: echo "device:"" {{ device }}"

fs_cryptsetup_test_mapper_name_{{ idx }}:
  cmd.run:
    - name: echo "mapper_name:"" {{ mapper_name }}"

fs_cryptsetup_test_mapper_dev_{{ idx }}:
  cmd.run:
    - name: echo "mapper_dev:"" {{ mapper_dev }}"

fs_cryptsetup_test_mount_point_{{ idx }}:
  cmd.run:
    - name: echo "mount_point:"" {{ mount_point }}"

fs_cryptsetup_device_fs_check_{{ idx }}:
  cmd.run:
    - name: echo "Device FS Check:"" device:"" {{ device }}"; lsblk -f {{ device }}

{# be very careful to prevent overwriting/overformatting of a drive
 # don't format the device if there is already a filesystem on it
-#}
fs_cryptsetup_luks_format_{{ idx }}:
  cmd.run:
    - name: echo '{{ cryptsetup_pw }}' | cryptsetup luksFormat {{ device }}
    - onlyif: stat {{ device }}
    - unless: cryptsetup isLuks {{ device }}
    - failhard: True

{# if we can't luksOpen this drive, then failhard
 # use 'unless:' clause to check for a mapper_dev
 # if there is already a mapper device open with this name, then skip this step
-#}
fs_cryptsetup_luks_open_{{ idx }}:
  cmd.run:
    - name: echo '{{ cryptsetup_pw }}' | cryptsetup luksOpen {{ device }} {{ mapper_name }}
    - onlyif: cryptsetup isLuks {{ device }}
    - unless: stat {{ mapper_dev }}
    - failhard: True

fs_cryptsetup_luks_fs_check_{{ idx }}:
  cmd.run:
    - name: echo "Luks FS Check:"" luks:"" {{ mapper_dev }}"; lsblk -f {{ mapper_dev }}


{# use 'onlyif:' clause to check if luks device is already opened
 # if the luks device is not already opened, then there's no use formatting it - so, skip this step
-#}
fs_cryptsetup_mkfs_{{ idx }}:
  cmd.run:
    - name: mkfs.ext4 {{ mapper_dev }}
    - unless: lsblk -f {{ mapper_dev }} | egrep 'ext4|xfs|crypto_LUKS'
    - onlyif: stat {{ mapper_dev }}
    - failhard: True

fs_cryptsetup_mount_dir_{{ idx }}:
  file.directory:
    - name: {{ mount_point }}
    - dir_mode: 755

fs_cryptsetup_mount_{{ idx }}:
  mount.mounted:
    - name: {{ mount_point }}
    - device: {{ mapper_dev }}
    - fstype: ext4
    - mkmnt: True
    - persist: False
    - dump: 1
    - pass_num: 2
    - failhard: True

fs_cryptsetup_chown_{{ idx }}:
  file.directory:
    - name: {{ mount_point }}
    - dir_mode: 755

{% endfor %}

