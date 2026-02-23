{% set data = salt['pillar.get']('data', {}) %}
{% set zk_minions = data.get('zk_minions', {}) %}

{% for minion,zk_id in zk_minions.items() -%}
build_quorum_{{minion}}:
  cmd.run:
    - name: >-
        /opt/zookeeper/bin/zkCli.sh reconfig -add server.{{zk_id}}={{minion}}.symphony.com:2182:2183:participant\;2181
    - onlyif: |
        [ "leader" = $(echo srvr | nc localhost 2181 | grep Mode | cut -d: -f 2|xargs) ]
{% endfor -%}
