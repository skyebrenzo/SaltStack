{% from 'common/env_vars.sls' import stype %}

{% set user = 'zookeeper' %}
{% set group = 'zookeeper' %}

{% set zk_boot_flag = salt['grains.get']('zk_boot', False) %}

{% if (stype == 'zookeeper' or 'zookeeper' in stype) and (zk_boot_flag == True) %}

zk_config_add_hz_map_override_starting:
  cmd.run:
    - name: echo "starting..."

zk_config_add_hz_map_override_dir:
  file.directory:
    - name: /data/bin
    - mode: 755

zk_config_add_hz_map_override_script:
  file.managed:
    - name: /data/bin/create_hz_map_override_config.sh
    - source: salt://release/files/create_hz_map_override_config.sh
    - mode: 755
    - user: {{ user }}
    - group: {{ group }}


zk_config_add_hz_map_override_run:
  cmd.run:
    - name: /data/bin/create_hz_map_override_config.sh > /tmp/create_hz_map_override_config.out 2>&1
    - runas: {{ user }}

{% endif %}

zk_config_add_hz_map_override_stopping:
  cmd.run:
    - name: echo stopping...

