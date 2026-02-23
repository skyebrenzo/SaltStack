{% 
  from 'perfdashboard/files/vars.jinja' import
    perfdashboard_current_link,
    perfuser,
    perfuser_group 
    with context 
%}

include:
  - perfdashboard.stopserver

startdashboard:
  cmd.script:
    - source: salt://perfdashboard/files/start.sh
    - cwd: {{ perfdashboard_current_link }}
    - user: {{ perfuser }}
    - groups: {{ perfuser_group }}
    - template: jinja
    - stateful: False
    - use_vt: True
  require:
    - sls: perfdashboard.stopserver
