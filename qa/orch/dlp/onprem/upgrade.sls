{% set tgt_pod = salt['pillar.get']('tgt_pod') -%}

{# Usage salt-run state.orch orch.dlp.onprem.upgrade --out=highstate pillar="{'tgt_pod':'sym-ac5-dev-chat-glb-1'}" saltenv=dev #}

orch_dlp_symproxy_upgrade_step0:
  cmd.run:
    - name: sh /srv/salt/qa/orch/dlp/files/config.sh {{ tgt_pod }} onprem false dlp;
