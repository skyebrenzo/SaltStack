{% from 'common/env_vars.sls' import env,pod_name,pod_config,pod_defaults %}

{% set fsdevs = salt['grains.get']('fs_devices') %}
{% if fsdevs is not defined or fsdevs == '' %}
{% set fsdevs = salt['pillar.get'](pod_config + ':' + 'fs_devices') %}
{% endif %}
{% if fsdevs is not defined or fsdevs == '' %}
{% set fsdevs = salt['pillar.get'](pod_defaults + ':' + 'fs_devices') %}
{% endif -%}
{% if fsdevs is not defined or fsdevs == '' %}
{% set fsdevs = [{'device': '/dev/xvdf',
                  'mapper_name': 'data',
                  'mapper_dev': '/dev/mapper/data',
                  'mount_point': '/data'}
                ] %}
{% endif %}

{% set cryptsetup_pw = salt['pillar.get'](pod_config + ':disk_encryption_key', '') %}
{% set cryptsetup_pw = salt['grains.get']('cryptsetup_pw', cryptsetup_pw) %}

{% for fd in fsdevs %}

{% set idx = loop.index|string -%}
{% set device = fd['device'] %}
{% set mapper_name = fd['mapper_name'] %}
{% set mapper_dev = fd['mapper_dev'] %}
{% set mount_point = fd['mount_point'] %}

fs_cryptsetup_device_fs_passphrase_check_{{ idx }}:
  cmd.run:
    - name: echo "$CRYPTSETUP_PW" | cryptsetup open -v --test-passphrase {{ device }} {{ mapper_name }}
    - env:
      - CRYPTSETUP_PW: '{{ cryptsetup_pw }}'
{% endfor %}
