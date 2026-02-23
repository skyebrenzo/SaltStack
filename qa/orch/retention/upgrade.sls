{# Usage salt-run state.orch orch.retention.upgrade --out=highstate pillar="{'tgt_pod':'sym-ac5-dev-chat-glb-1', 'component':'retention'}" saltenv=dev #}

{% set tgt_pod = salt['pillar.get']('tgt_pod') -%}
{% set component = salt['pillar.get']('component') -%}

orch_dlp_symproxy_upgrade_step0:
  cmd.run:
    - name: sh /srv/salt/qa/orch/retention/files/config.sh {{ tgt_pod }} {{ component }};
