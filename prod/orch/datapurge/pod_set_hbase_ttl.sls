{#
  Set Hbase TTL on target pods
  Usage:
    salt-run state.orch orch.datapurge.pod_set_hbase_ttl pillar="{'tgt_pods':['sym-es44-dev-chat-glb-3'],'ttl':365,'ess':'SRE-1'}" saltenv=$ENV_SALT
  Sample ESS with manual steps:
    [ESS-15170] Enable DataPurge on the SUP pod - UAT - SYM - JIRA - https://perzoinc.atlassian.net/browse/ESS-15170
#}
{% set tgt_pods = salt.pillar.get('tgt_pods', []) %}
{% set ttl = salt.pillar.get('ttl', '') %}
{% set ess = salt.pillar.get('ess', '') %}
{% if ess != '' and ttl != '' %}
{% do salt.log.info("Params: %s/%s"%(tgt_pods,saltenv)) %}
{% for pod_logical_name in tgt_pods %}
  {% set all_minions = salt.saltutil.cmd('G@pod_name:%s'%(pod_logical_name), 'grains.get', arg=[ 'host' ], tgt_type='compound').keys() %}
  {% set pod_pillar = salt.saltutil.runner('pillar.show_pillar', minion=all_minions[0])[pod_logical_name] %}
  {% set tomcat_minions = pod_pillar['services']['tomcat'] %}
  {% set mongo_minions = pod_pillar['services']['mongo'] %}
  {% set hbase_minions = pod_pillar['services']['hbase'] %}
  {% set mongo_master = { 'master': '' } %}
  {% for minion in mongo_minions %}
    {% set test_if_master = salt.saltutil.cmd(minion, 'cmd.run', arg=[ "/opt/mongo/bin/mongo maestro --quiet --ssl --sslAllowInvalidCertificates --eval 'db.isMaster().ismaster'" ])[minion]['ret'] %}
    {% if test_if_master == 'true' %}
      {% if mongo_master.update({ 'master': minion}) %}{%- endif %}
    {% endif %}
  {% endfor %}
  {% set zk_first_minion = pod_pillar['services']['zookeeper']|first %}
  {% set ticker = pod_logical_name.split('-')[0] + '-' %}
  {% set hbase_master = salt.saltutil.cmd(zk_first_minion, 'cmd.run', arg=[ "/opt/zookeeper/bin/zkCli.sh get /hbase/master 2>/dev/null | paste -d\" \" -s | sed -e 's/^.*%s/%s/g' | sed -e 's/\.symphony\.com.*$//'"%(ticker,ticker)], tgt_type='glob')[zk_first_minion]['ret'] %}
  {% if (hbase_master in hbase_minions) and (mongo_master['master'] in mongo_minions) %}
    {% do salt.log.info('Mongo master: %s' % mongo_master['master']) %}
    {% do salt.log.info('HBase master: %s' % hbase_master) %}
    {% set ltc_exists = salt.saltutil.cmd(hbase_master, 'file.file_exists', arg=[ "/data/utils/sbin/keystoreScripts/ltc.sh" ])[hbase_master]['ret'] %}
    {% if ltc_exists == false %}
{{ hbase_master }}_sbe_prerequisite_not_found:
  test.fail_without_changes:
    - name: SBE provided 'ltc.sh' script doesn't exists on {{ pod_logical_name}}, cannot set ttl on {{ hbase_master }}
    {% else %}
      {% for tomcat_minion in tomcat_minions %}
{{ tomcat_minion }}_tomcat_stop:
    salt.state:
      - sls: tomcat.stop,tomcat.force_stop
      - saltenv: {{ saltenv }}
      - tgt: {{ tomcat_minion }}
      {% endfor %}
{{ mongo_master['master'] }}_mongo_backup_fix_script:
    salt.state:
      - sls: mongo.fix_mongo_backup
      - saltenv: {{ saltenv }}
      - tgt: {{ mongo_master['master'] }}
{{ mongo_master['master'] }}_mongo_backup_do_backup:
    salt.function:
      - name: cmd.run
      - arg:
        - "/data/bin/mongo_backup.py 7"
        - "runas=root"
      - tgt: {{ mongo_master['master'] }}
{{ hbase_master }}_set_hbase_ttl:
    salt.state:
        - sls: orch.datapurge.minion_set_hbase_ttl
        - saltenv: {{ saltenv }}
        - pillar:
            ttl: "{{ ttl }}"
            ess: "{{ ess }}"
        - tgt: {{ hbase_master }}
        - require:
            - salt: {{ mongo_master['master'] }}_mongo_backup_do_backup
      {% for tomcat_minion in tomcat_minions %}
{{ tomcat_minion }}_tomcat_start:
    salt.state:
      - sls: tomcat.start
      - saltenv: {{ saltenv }}
      - tgt: {{ tomcat_minion }}
      {% endfor %}
    {% endif %}
  {% else %}
{{ pod_logical_name }}_fail_pod_not_ok:
  test.fail_without_changes:
    - name: HBase master or Mongo master not found, cannot set TTL
  {% endif %}
{% endfor %}
{% else %}
fail_prerequisites_not_met:
  test.fail_without_changes:
    - name: Please provide an ESS and TTL to launch this state, cannot proceed without it
{% endif %}
