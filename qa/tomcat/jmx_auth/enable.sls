{% from 'common/env_vars.sls' import env %}
{% set pod_logical_name = salt['pillar.get']('pod_logical_name') -%}

{# Usage salt-run state.orch tomcat.jmx_auth.enable pillar="{'pod_logical_name':'sym-sre34-qa-chat-glb-1'}" saltenv=qa #}

apply_tomcat_config:
  salt.state:
    - saltenv: {{ env }}
    - tgt: 'E@{{ pod_logical_name }} and G@stype:tomcat'
    - tgt_type: compound
    - sls:
      - tomcat.jmx_auth.tomcat_config

tomcat_stop:
  salt.state:
    - saltenv: {{ env }}
    - tgt: 'E@{{ pod_logical_name }} and G@stype:tomcat'
    - tgt_type: compound
    - sls:
      - tomcat.stop

tomcat_force_stop:
  salt.state:
    - saltenv: {{ env }}
    - tgt: 'E@{{ pod_logical_name }} and G@stype:tomcat'
    - tgt_type: compound
    - sls:
      - tomcat.force_stop

tomcat_start:
  salt.state:
    - saltenv: {{ env }}
    - tgt: 'E@{{ pod_logical_name }} and G@stype:tomcat'
    - tgt_type: compound
    - sls:
      - tomcat.start