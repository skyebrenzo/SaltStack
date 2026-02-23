{% set tgt_pod = salt['pillar.get']('tgt_pod') -%}
{% from 'common/env_vars.sls' import env %}

{# Usage salt-run state.orch hadoop.ha.convert_ha pillar="{'tgt_pod':'sym-qa5-qa-chat-glb-3-ause1'}" saltenv=qa #}

# --------------------------------------------------------------------------------------
# salt "${MINION_APPS}" state.sls symphony.stop saltenv="${SALTENV}"
# salt "${MINION_APPS}" state.sls symphony.force_stop saltenv="${SALTENV}"
# --------------------------------------------------------------------------------------

hadoop_ha_step1:
  salt.state:
    - tgt: 'E@{{ tgt_pod }}-* and G@stype:tomcat'
    - tgt_type: compound
    - sls:
      - symphony.stop
    - saltenv: {{ env }}

hadoop_ha_step2:
  salt.state:
    - tgt: 'E@{{ tgt_pod }}-* and G@stype:tomcat'
    - tgt_type: compound
    - sls:
      - symphony.force_stop
    - saltenv: {{ env }}

# --------------------------------------------------------------------------------------
# salt "${MINION_HBS}" state.sls hadoop.ha.safe saltenv="${SALTENV}"
# --------------------------------------------------------------------------------------

hadoop_ha_step3:
  salt.state:
    - saltenv: {{ env }}
    - tgt: 'E@{{ tgt_pod }}-* and G@stype:hslave'
    - tgt_type: compound
    - sls:
      - hadoop.ha.safe

# --------------------------------------------------------------------------------------
# salt "${MINION_HBS}" state.sls hadoop.stop saltenv="${SALTENV}"
# --------------------------------------------------------------------------------------

hadoop_ha_step4:
  salt.state:
    - saltenv: {{ env }}
    - tgt: 'E@{{ tgt_pod }}-* and G@stype:hslave'
    - tgt_type: compound
    - sls:
      - hadoop.stop

wait_stop:
  cmd.run:
    - name: sleep 180

hadoop_ha_step5:
  salt.state:
    - saltenv: {{ env }}
    - tgt: 'E@{{ tgt_pod }}-* and G@stype:hslave'
    - tgt_type: compound
    - sls:
      - hadoop.force_stop


# --------------------------------------------------------------------------------------
# salt "${MINION_HBS}" state.sls hadoop.hadoop_config saltenv="${SALTENV}"
# salt "${MINION_HBS}" state.sls hadoop.hadoop_start saltenv="${SALTENV}"
# salt "${MINION_HBS}" state.sls hadoop.ha.jn saltenv="${SALTENV}"
# salt "${MINION_HBS}" state.sls hadoop.ha.zk saltenv="${SALTENV}"
# salt "${MINION_HBS}" state.sls hadoop.ha.nn2 saltenv="${SALTENV}"
# salt "${MINION_HBS}" state.sls hadoop.hadoop_start saltenv="${SALTENV}"
# --------------------------------------------------------------------------------------

hadoop_ha_step7:
  salt.state:
    - saltenv: {{ env }}
    - tgt: 'E@{{ tgt_pod }}-* and G@stype:hslave'
    - tgt_type: compound
    - sls:
      - hadoop.hadoop_config

hadoop_ha_step8:
  salt.state:
    - saltenv: {{ env }}
    - tgt: 'E@{{ tgt_pod }}-* and G@stype:hslave'
    - tgt_type: compound
    - sls:
      - hadoop.hadoop_start

hadoop_ha_step9:
  salt.state:
    - saltenv: {{ env }}
    - tgt: 'E@{{ tgt_pod }}-* and G@stype:hslave'
    - tgt_type: compound
    - sls:
      - hadoop.ha.jn

hadoop_ha_step10:
  salt.state:
    - saltenv: {{ env }}
    - tgt: 'E@{{ tgt_pod }}-* and G@stype:hslave'
    - tgt_type: compound
    - sls:
      - hadoop.ha.zk

hadoop_ha_step11:
  salt.state:
    - saltenv: {{ env }}
    - tgt: 'E@{{ tgt_pod }}-* and G@stype:hslave'
    - tgt_type: compound
    - sls:
      - hadoop.ha.nn2

hadoop_ha_step12:
  salt.state:
    - saltenv: {{ env }}
    - tgt: 'E@{{ tgt_pod }}-* and G@stype:hslave'
    - tgt_type: compound
    - sls:
      - hadoop.hadoop_start

# --------------------------------------------------------------------------------------
# salt "${MINION_HBS}" state.sls hadoop.hbase_config saltenv="${SALTENV}"
# salt "${MINION_HBS}" state.sls hadoop.hbase_start saltenv="${SALTENV}"
# --------------------------------------------------------------------------------------

hadoop_ha_step13:
  salt.state:
    - saltenv: {{ env }}
    - tgt: 'E@{{ tgt_pod }}-* and G@stype:hslave'
    - tgt_type: compound
    - sls:
      - hadoop.hbase_config

hadoop_ha_step14:
  salt.state:
    - saltenv: {{ env }}
    - tgt: 'E@{{ tgt_pod }}-* and G@stype:hslave'
    - tgt_type: compound
    - sls:
      - hadoop.hbase_start


# --------------------------------------------------------------------------------------
# salt "${MINION_APPS}" state.sls symphony.start saltenv="${SALTENV}"
# --------------------------------------------------------------------------------------

hadoop_ha_step15:
  salt.state:
    - saltenv: {{ env }}
    - tgt: 'E@{{ tgt_pod }}-* and G@stype:tomcat'
    - tgt_type: compound
    - sls:
      - symphony.start