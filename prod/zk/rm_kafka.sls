{% from 'common/env_vars.sls' import env,stype,user,group,zk_quorum %}

{% set zk_boot = salt['grains.get']('zk_boot', False) %}

{% if zk_boot == True %} #{

zk_rm_kafka_bin_dir:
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

zk_rm_kafka_js:
  file.managed:
    - name: /data/bin/rm_kafka.js
    - source: salt://zk/rm_kafka.jinja
    - user: {{ user }}
    - group: {{ group }}
    - mode: 755
    - template: jinja

zk_rm_kafka:
  cmd.run:
    - name: cat /data/bin/rm_kafka.js | /opt/zookeeper/bin/zkCli.sh -server {{ zk_quorum }}

{% endif %} #}

