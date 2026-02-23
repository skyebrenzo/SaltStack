{% from 'common/env_vars.sls' import env,hostname %}

{% set data = salt['pillar.get']('data', {}) %}
{% set minions = data.get('Minions', data) %}

{% for minion in minions -%}
# get zkid for each host and exclude leader
{% set old_zkid_array = minion[-1] %}
{% set leader_status = salt['cmd.shell']('echo srvr | nc {minion} 2181 | grep Mode | cut -d: -f 2|xargs'.format(minion=minions)) %}

{% if leader_status == 'follower' %}
build_quorum_{{minion}}:
  cmd.run:
    - name: >-
        /opt/zookeeper/bin/zkCli.sh reconfig -remove {{ old_zkid_array }}
    - onlyif: |
        [ "leader" = "$(echo srvr | nc {{minion}} 2181 | grep Mode | cut -d: -f 2|xargs)" ]

{% endif %}

{% endfor %}
