{% from 'common/env_vars.sls' import env %}
{% set pod_logical_name = salt['pillar.get']('pod_logical_name') -%}

{# Usage salt-run state.orch mongo.scram.rollback pillar="{'pod_logical_name':'sym-qa5-qa-chat-glb-3'}" saltenv=qa #}

apply_mongo_config:
  salt.state:
    - saltenv: {{ env }}
    - tgt: 'E@{{ pod_logical_name }} and G@stype:mongo'
    - tgt_type: compound
    - sls:
      - mongo.scram.mongo_config_rollback

stop_mongo_nodes:
  salt.state:
    - saltenv: {{ env }}
    - tgt: 'E@{{ pod_logical_name }} and G@stype:mongo'
    - tgt_type: compound
    - sls:
      - mongo.stop

start_mongo_nodes:
  salt.state:
    - saltenv: {{ env }}
    - tgt: 'E@{{ pod_logical_name }} and G@stype:mongo'
    - tgt_type: compound
    - sls:
      - mongo.start

zk_config:
  salt.state:
    - saltenv: {{ env }}
    - tgt: 'E@{{ pod_logical_name }} and G@stype:zookeeper'
    - tgt_type: compound
    - sls:
      - mongo.scram.zk_config_rollback

tomcat_stop:
  salt.state:
    - saltenv: {{ env }}
    - tgt: 'E@{{ pod_logical_name }} and G@stype:tomcat'
    - tgt_type: compound
    - sls:
      - tomcat.stop

tomcat_start:
  salt.state:
    - saltenv: {{ env }}
    - tgt: 'E@{{ pod_logical_name }} and G@stype:tomcat'
    - tgt_type: compound
    - sls:
      - tomcat.start