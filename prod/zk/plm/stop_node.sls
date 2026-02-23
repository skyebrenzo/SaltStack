{% from 'common/env_vars.sls' import env,hostname %}

{% set minions = salt['pillar.get']('data', {}) %}


{% for minion in minions -%}

stop_legacy_{{minion}}:
  cmd.run:
    - name: "service zookeeper stop"


{% endfor %}

