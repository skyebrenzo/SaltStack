{% from 'common/env_vars.sls' import env,stype,os,hostname,domain with context %}

{% set zk_boot = salt['grains.get']('zk_boot', False) %}

{% if zk_boot == True %} #{

zk_rm_solr_bin_dir:
    file.directory:
    - name: /data/bin
    - user: centos
    - group: centos
    - dir_mode: 755
    - file_mode: 755
    - recurse:
        - user
        - group
        - mode

zk_rm_solr_js:
  file.managed:
    - name: /data/bin/rm_solr.js
    - source: salt://zk/rm_solr.jinja
    - user: centos
    - group: centos
    - mode: 755
    - template: jinja

zk_rm_solr:
  cmd.run:
    - name: cat /data/bin/rm_solr.js | /opt/zookeeper/bin/zkCli.sh

{% endif %} #}