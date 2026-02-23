{% set tgt_pod = salt['pillar.get']('tgt_pod') -%}

{# Usage salt-run state.orch orch.wipe_data --out=highstate pillar="{'tgt_pod':'sym-qa34-qa-chat-glb-1-ause1'}" saltenv=qa #}

orch_wipe_data_step1:
  salt.state:
    - tgt: 'E@{{ tgt_pod }}-* and G@stype:mongo'
    - tgt_type: compound
    - sls:
      - mongo.data_wipe
      - mongo.create_collections
      - mongo.create_entities
      - mongo.create_keymanager
      - mongo.create_ceservice
      - release.mongo_scripts

orch_wipe_data_step2:
  salt.state:
    - tgt: 'E@{{ tgt_pod }}-* and G@stype:hslave'
    - tgt_type: compound
    - sls:
      - hbase.data_wipe
      - pod.boot.hbase
      - release.hbase_scripts
