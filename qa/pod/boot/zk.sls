{% from 'common/env_vars.sls' import env,stype,user,group,zk_quorum %}

{% set zk_boot = salt['grains.get']('zk_boot', False) %}

{% if zk_boot == True %} #{

pod_boot_zk_dir:
    file.directory:
    - name: /data/bin
    - user: {{ user }}
    - group: {{ group }}
    - dir_mode: 755
    - file_mode: 755
    - recurse:
        - user
        - group
        - mode

pod_boot_zk_js:
  file.managed:
    - name: /data/bin/boot_zk.js
    - source: salt://pod/boot/zk.jinja
    - user: {{ user }}
    - group: {{ group }}
    - mode: 755
    - template: jinja

pod_boot_zk:
  cmd.run:
    - name: cat /data/bin/boot_zk.js | /opt/zookeeper/bin/zkCli.sh -server {{ zk_quorum }}

{% endif %} #}

