{% 
  from 'perfdashboard/files/vars.jinja' import
    perfuser,
    perfuser_fullname,
    perfuser_home
    with context 
%}

{{ perfuser }}:
  user:
    - present
    - fullname: {{ perfuser_fullname }}
    - shell: /bin/bash
    - home: {{ perfuser_home }}
    - uid: 4000
    - groups:
      - users
