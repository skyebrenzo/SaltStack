{#
  Count rows on target pods
  Usage:
    salt-run state.orch orch.datapurge.pod_count_rows pillar="{'tgt_pods':['sym-es44-dev-chat-glb-3']}" saltenv=$ENV_SALT
  References:
    - hadoop - Hbase quickly count number of rows - Stack Overflow - https://stackoverflow.com/questions/11375098/hbase-quickly-count-number-of-rows
    - SaltStack: Setting a jinja2 variable from an inner block scope – Fabian Lee : Software Engineer - https://fabianlee.org/2016/10/18/saltstack-setting-a-jinja2-variable-from-an-inner-block-scope/
#}
{% set tgt_pods = salt.pillar.get('tgt_pods', []) %}
{% set checks = salt.pillar.get('checks', {
    'hbase': true,
    'mongo': true,
    'audit': true
  })
%}
{% do salt.log.info("Params: %s/%s"%(tgt_pods,saltenv)) %}
{% for pod_logical_name in tgt_pods %}
  {% set all_minions = salt.saltutil.cmd('G@pod_name:%s'%(pod_logical_name), 'grains.get', arg=[ 'host' ], tgt_type='compound').keys() %}
  {% set pod_pillar = salt.saltutil.runner('pillar.show_pillar', minion=all_minions[0])[pod_logical_name] %}
  {% if checks['hbase'] == true %}
    {% do salt.log.info('Performing HBase rows count') %}
    {% set zk_first_minion = pod_pillar['services']['zookeeper']|first %}
    {% do salt.log.info('ZK First Minion: %s'%zk_first_minion) %}
    {% set hbase_master = salt.saltutil.cmd(zk_first_minion, 'cmd.run', arg=[ "/opt/zookeeper/bin/zkCli.sh get /hbase/master 2>/dev/null | paste -d\" \" -s | sed -e 's/^.*%s/%s/g' | sed -e 's/\.symphony\.com.*$//'"%(pod_logical_name,pod_logical_name)])[zk_first_minion]['ret'] %}
    {% if hbase_master is match(pod_logical_name) %}
    {% do salt.log.info('Hbase master: %s'%hbase_master) %}
{{ pod_logical_name }}_hbase_tables_count:
  salt.state:
    - sls: orch.datapurge.minion_hbase_count_rows
    - saltenv: {{ saltenv }}
    - tgt: {{ hbase_master }}
    {% else %}
      {% do salt.log.info('No HBase master found.') %}
    {% endif %}
  {% endif %}
  {% if checks['mongo'] == true %}
    {% do salt.log.info('Performing Mongo rows count') %}
    {% set mongo_minions = pod_pillar['services']['mongo'] %}
    {% do salt.log.info('Mongo minions: %s'%mongo_minions) %}
    {% set mongo_master = { 'master': '' } %}
    {% for minion in mongo_minions %}
      {% set test_if_master = salt.saltutil.cmd(minion, 'cmd.run', arg=[ "/opt/mongo/bin/mongo maestro --quiet --ssl --sslAllowInvalidCertificates --eval 'db.isMaster().ismaster'" ]) %}
      {% if test_if_master[minion]['ret'] == 'true' %}
        {% if mongo_master.update({ 'master': minion}) %}{%- endif %}
      {% endif %}
    {% endfor %}
    {% if mongo_master['master'] != '' %}
      {% do salt.log.info('Mongo master: %s'%mongo_master['master']) %}
{{ pod_logical_name }}_mongo_mongo_count_rows:
  salt.state:
    - sls: orch.datapurge.minion_mongo_count_rows
    - saltenv: {{ saltenv }}
    - tgt: {{ mongo_master['master'] }}
    {% endif %}
  {% endif %}
  {% if checks['audit'] == true %}
    {% do salt.log.info('Performing AuditTrail records count') %}
    {% set elk_minions = pod_pillar['services']['elasticsearch'] %}
    {% set elk_first_minion = elk_minions|first %}
    {% do salt.log.info('ELK first minion: %s'%elk_first_minion) %}
{{ pod_logical_name }}_audit_trail_count:
  salt.function:
    - name: cmd.run
    - arg:
        - "curl -sk -X GET \"localhost:9200/audit-all/_count\" -H 'Content-Type: application/json' -d '{ \"query\": { \"bool\": { \"must_not\": { \"terms\" : { \"resource_contentExportClientRequest\" : [\"advancedhealthcheck\"]}}}}}' | jq .count"
    - tgt: {{ elk_first_minion }}
  {% endif %}
{% endfor %}
