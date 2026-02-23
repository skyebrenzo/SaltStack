# snapshot_minions.sls
# Usage:
# MANIFEST='{minions: ["jpm-na-uat-chat-glb-3-ause1-hbs1","jpm-na-uat-chat-glb-3-ause1-hbs2","jpm-na-uat-chat-glb-3-ause1-hbs3"], path: "/dev/xvdf"}'
# salt-run state.orch orch.utils.snapshot_minions pillar="$MANIFEST"

{%- set minions = salt['pillar.get']('minions', []) %}
{%- set path = salt['pillar.get']('path', '/dev/xvdf') %}
{%- if minions is string %}
  {%- set minions = minions.split(',') %}
{%- endif %}

{%- for this_minion in minions %}

{# Calling another orch state. See: https://groups.google.com/g/salt-users/c/GVS7J2q6Znw?pli=1 #}
{{this_minion}}_snapshot_minion:
  salt.runner:
    - parallel: True
    - name: state.orchestrate
    - mods: orch.utils.snapshot_minion_helper
    - pillar:
        minion: "{{this_minion}}"
        path: "{{path}}"

{%- endfor %} # minions