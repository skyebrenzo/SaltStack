{% set data = salt['pillar.get']('data', {}) %}
{% set zleader = data.get('Zleader', 'abc1') %}
# get zkid of leader for connectivity test


check_leader_quorum:
  cmd.run:
    - name: /opt/zookeeper/bin/zkCli.sh config | grep -c server.{{zleader[-1]}}



