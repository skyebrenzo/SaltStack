ns_highstate:
  salt.state:
    - tgt: 'G@pod:dev11 and G@stype:nameserver'
    - tgt_type: compound
    - highstate: True

zk_highstate:
  salt.state:
    - tgt: 'G@pod:dev11 and G@stype:zookeeper'
    - tgt_type: compound
    - highstate: True

solr_fake_false:
  salt.state:
    - tgt: 'G@pod:dev11 and G@stype:solr'
    - tgt_type: compound
    - sls: orchestration.fake_false
    - onfail:
      - cmd: solr_fail_cmd

kafka_highstate:
  salt.state:
    - tgt: 'G@pod:dev11 and G@stype:kafka'
    - tgt_type: compound
    - highstate: True
    - require:
      - salt: solr_fake_false

solr_fail_cmd:
  cmd.run:
    - name: echo "automatically fixing solr fail..."