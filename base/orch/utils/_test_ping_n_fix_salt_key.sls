# _test_ping_n_fix_salt_key.sls
# MANIFEST='{minion: "sre7-na-uat-chat-glb-3-aeuw1-aha2"}'
# salt-run state.orch orch.utils._test_ping_n_fix_salt_key pillar="$MANIFEST"

{%- set this_minion = salt['pillar.get']('minion', "") %}

{# Accept the lost minion once found in between Unaccepted Keys and Rejected Keys #}
{{this_minion}}_fix_accepted_by_master:
  cmd.run:
    - names:
      - salt-key -a {{this_minion}} -y
    - runas: root
    - onlyif: salt-key -L | awk '/Unaccepted Keys:/{ f = 1; next } /Rejected Keys:/{ f = 0 } f' | grep '{{this_minion}}'

{# Ping test as readiness probe #}
{{this_minion}}_test_ping:
  salt.function:
    - name: test.ping
    - tgt: {{this_minion}}
    - tgt_type: 'glob'