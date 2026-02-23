{% from 'common/env_vars.sls' import env,stype,os,user,group,zk_quorum %}

{% set hadoop_install_dir = '/data/hadoop' %}
{% set zk_boot = salt['grains.get']('zk_boot', False) %}

{% if stype == 'hmaster' or 'hmaster' in stype %}

hadoop_destroy_hdfs:
  file.absent:
    - name: /data/dfs

{% endif %}

{% if zk_boot == True %} #{

hadoop_destroy_zk_dir:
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

hadoop_destroy_zk_js:
  file.managed:
    - name: /data/bin/hadoop_destroy_zk.js
    - source: salt://hadoop/destroy_zk.jinja
    - user: {{ user }}
    - group: {{ group }}
    - mode: 755
    - template: jinja

hadoop_destroy_zk:
  cmd.run:
    - name: cat /data/bin/hadoop_destroy_zk.js | /opt/zookeeper/bin/zkCli.sh -server {{ zk_quorum }}

{% endif %} #}

