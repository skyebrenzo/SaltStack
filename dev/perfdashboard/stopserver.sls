{%
  from 'perfdashboard/files/vars.jinja' import
    perfdashboard_current_link,
    perfuser,
    perfuser_group
    with context
%}

stopdashboard:
  cmd.script:
    - source: salt://perfdashboard/files/stop.sh
    - cwd: {{ perfdashboard_current_link }}
    - user: {{ perfuser }}
    - groups: {{ perfuser_group }}
    - template: jinja
    - stateful: False
    - use_vt: True