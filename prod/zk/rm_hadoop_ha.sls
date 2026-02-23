{% from 'common/env_vars.sls' import env,stype,user,group,zk_quorum %}
{% set zk_boot = salt['grains.get']('zk_boot', False) %}

{% if zk_boot == True %} #{

zk_rm_hadoop_ha_bin_dir:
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

zk_rm_hadoop_ha_js:
  file.managed:
    - name: /data/bin/rm_hadoop_ha.js
    - source: salt://zk/rm_hadoop_ha.jinja
    - user: centos
    - group: centos
    - mode: 755
    - template: jinja

{% for line in salt['file.read']('/data/bin/rm_hadoop_ha.js').splitlines() %}
zk_rm_hadoop_ha_{{ loop.index }}:
  cmd.run:
    - name: echo "{{ line }}" | /opt/zookeeper/bin/zkCli.sh -server {{ zk_quorum }}
{% endfor %}

{% endif %} #}

