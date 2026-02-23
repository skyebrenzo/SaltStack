{% from 'common/env_vars.sls' import env,stype,user,group,zk_quorum %}

{% set zk_boot = salt['grains.get']('zk_boot', False) %}

{% if zk_boot == True %} #{

zk_rm_hbase_bin_dir:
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

zk_rm_hbase_js:
  file.managed:
    - name: /data/bin/rm_hbase.js
    - source: salt://zk/rm_hbase.jinja
    - user: {{ user }}
    - group: {{ group }}
    - mode: 755
    - template: jinja

{% for line in salt['file.read']('/data/bin/rm_hbase.js').splitlines() %}
zk_rm_hbase_{{ loop.index }}:
  cmd.run:
    - name: echo "{{ line }}" | /opt/zookeeper/bin/zkCli.sh -server {{ zk_quorum }}
{% endfor %}



{% endif %} #}

