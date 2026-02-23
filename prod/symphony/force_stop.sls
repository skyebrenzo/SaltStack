{% from 'common/env_vars.sls' import stype %}

{% if stype == 'tomcat' or 'tomcat' in stype %}
symphony_force_stop:
  cmd.run:
    - name: pkill -u tomcat > /dev/null 2>&1; echo

symphony_force_kill:
  cmd.run:
    - name: pkill -9 -u tomcat > /dev/null 2>&1; echo
{% endif %}

fix_empty_state_symphony_force_stop:
  cmd.run:
    - name: /bin/true
    - unless: /bin/true
    