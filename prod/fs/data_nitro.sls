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
                  'mount_point': '/data'},
                  {'device': '/dev/nvme1n1',
                  'mount_point': '/data2'},
                  {'device': '/dev/nvme3n1',
                  'mount_point': '/data3'}
                ] %}
{% endif %}

fs_device_mapper:
  pkg.latest:
    - name: device-mapper

{% for fd in fsdevs %}

{% set idx = loop.index|string -%}
{% set device = fd['device'] %}
{% set mount_point = fd['mount_point'] %}


fs_nitro_mkfs_{{ idx }}:
  cmd.run:
    - name: mkfs.ext4 {{ device }}
    - unless: lsblk -f {{ device }} | egrep 'ext4|xfs|crypto_LUKS'
    - onlyif: stat {{ device }}
    - failhard: True

fs_nitro_mount_dir_{{ idx }}:
  file.directory:
    - name: {{ mount_point }}
    - dir_mode: 755

fs_nitro_mount_{{ idx }}:
  mount.mounted:
    - name: {{ mount_point }}
    - device: {{ device }}
    - fstype: ext4
    - mkmnt: True
    - persist: False
    - dump: 1
    - pass_num: 2
    - failhard: True

fs_nitro_chown_{{ idx }}:
  file.directory:
    - name: {{ mount_point }}
    - dir_mode: 755

{% endfor %}

