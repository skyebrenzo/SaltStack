{% set tgt_pod = salt['pillar.get']('tgt_pod') -%}

{# Usage salt-run state.orch orch.upgrade --out=highstate pillar="{'tgt_pod':'jpm-na-uat-chat-glb-3-ause1'}" saltenv=uat #}

refresh_pillar:
  salt.function:
   - name: saltutil.refresh_pillar
   - tgt: '{{ tgt_pod }}-*'

orch_upgrade_step1:
  salt.state:
    - tgt: 'E@{{ tgt_pod }}-* and G@stype:tomcat'
    - tgt_type: compound
    - sls:
      - monitor.client.sensu.utils.silence
      - monitor.datadog.downtime_minion_1h
      - nginx
      - symphony.stop
      - symphony.wait
      - symphony.force_stop
      - symphony.uninstall
      - wenger.uninstall
      - common.repo
      - wenger.install
      - tomcat.config
      - tomcat.creds
      - symphony.wait
      - symphony.cecs_init_keys
      - symphony.install
      - webrtc.config
      - symphony.cecs
      - agent
      - xpod
      - security.perms

orch_upgrade_step2:
  salt.state:
    - tgt: 'E@{{ tgt_pod }}-* and G@stype:zookeeper'
    - tgt_type: compound
    - sls:
      - wenger.uninstall
      - common.repo
      - wenger.install
      - zk.config_gen2
      - zk.rm_symphony
      - zk.config_load

orch_upgrade_step3:
  salt.state:
    - tgt: 'E@{{ tgt_pod }}-* and G@stype:mongo'
    - tgt_type: compound
    - sls:
      - wenger.uninstall
      - common.repo
      - wenger.install
      - webrtc.config
      - release.client_event_logging.config
      - release.mongo_scripts

orch_upgrade_step4:
  salt.state:
    - tgt: 'E@{{ tgt_pod }}-* and G@stype:hslave'
    - tgt_type: compound
    - sls:
      - wenger.uninstall
      - common.repo
      - wenger.install
      - release.hbase_scripts

# --------------------------------------------------------------------------------------
# removed the tomcat stype here
# HZ nodes can only have hazelcast stype; monitoring will depend on this setting as well
# --------------------------------------------------------------------------------------
orch_upgrade_step5:
  salt.state:
    - tgt: 'E@{{ tgt_pod }}-* and G@stype:hazelcast'
    - tgt_type: compound
    - sls:
      - symphony.upgrade_hzserver

orch_upgrade_step6:
  salt.state:
    - tgt: 'E@{{ tgt_pod }}-* and G@stype:solr'
    - tgt_type: compound
    - sls:
      - wenger.uninstall
      - common.repo
      - wenger.install
      - solr.config_schema
      - solr.config_zk
      - solr.core_reload

orch_upgrade_step7:
  salt.state:
    - tgt: 'E@{{ tgt_pod }}-* and G@stype:tomcat'
    - tgt_type: compound
    - sls:
      - symphony.start

orch_upgrade_step8:
  salt.state:
    - tgt: 'E@{{ tgt_pod }}-*'
    - sls:
      - monitor.client
