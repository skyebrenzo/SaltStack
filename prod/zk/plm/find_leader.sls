{% set data = salt['pillar.get']('data', {}) %}
{% set minions = data.get('Minions', '') %}

{% for minion in minions -%}
find_leader_{{minion}}:
  cmd.run:
    - name: "/opt/zookeeper/bin/zkCli.sh reconfig -add server.{{zk_id}}={{minion}}:2182:2183:participant;2181"
    - onlyif: |
        [ "leader" = $(echo srvr | nc localhost 2181 | grep Mode | cut -d: -f 2|xargs) ]
{% endfor -%}

check_zk_sync:
  cmd.script:
    - name: "salt://zk/files/sync_check.sh"
    - onlyif: |
        [ "leader" = $(echo srvr | nc localhost 2181 | grep Mode | cut -d: -f 2|xargs) ]


