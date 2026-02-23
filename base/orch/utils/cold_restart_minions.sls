# cold_restart_minions.sls
# Usage:
# MANIFEST='{minions: ["sre7-na-uat-chat-glb-3-aeuw1-aha1","sre7-na-uat-chat-glb-3-aeuw1-aha2","sre7-na-uat-chat-glb-3-aeuw1-aha3"]}'
# salt-run state.orch orch.utils.cold_restart_minions pillar="$MANIFEST"

{%- set minions = salt['pillar.get']('minions', []) %}
{%- if minions is string %}
  {%- set minions = minions.split(',') %}
{%- endif %}

{%- for this_minion in minions %}

{# Calling another orch state. See: https://groups.google.com/g/salt-users/c/GVS7J2q6Znw?pli=1 #}
{{this_minion}}_cold_restart:
  salt.runner:
    - name: state.orchestrate
    - mods: orch.utils.cold_restart_minion_helper
    - parallel: True
    - pillar:
        minion: "{{this_minion}}"

{%- endfor %}