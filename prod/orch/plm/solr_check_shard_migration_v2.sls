{% set payload = salt['pillar.get']('sqs_data', {}) %}
{% set taskToken = payload.get('TaskToken', '') %}
{% set pod_name = payload.get('PodName', '') %}
{% set minions = payload.get('NewMinions', []) %}
{% set request_id = payload.get('RequestId', '') %}
{% set saltenv = salt['config.get']('env') %}
{% set cb_profile = payload.get('profile', 'pod-scaler') %}
{% set collections = ['directory', 'room', 'socialmessage'] %}

{% do salt.log.debug(pod_name) %}
{% set shardsMigrationState = {'shardsMigrated': True, 'shardsMigrationFailed': False} %}

{% if minions|length %}
{% set shard_status = salt['cmd.run']('curl -sk -XGET "https://{host}:8883/solr/admin/collections?action=CLUSTERSTATUS&wt=json"'.format(host=minions[0])) %}
{% endif %}

{% for collection in collections %}
{% for minion in minions %}
{% set rid = '{req_id}-{collection}-{minion}'.format(req_id=request_id,collection=collection, minion=minion) %}
{% set migration_status = salt['cmd.run']('curl -sk -XGET "https://{host}:8883/solr/admin/collections?action=REQUESTSTATUS&requestid={rid}&wt=json"'.format(host=minions[0], rid=rid)) %}
{% set raw_status = {'jobstatus': migration_status, 'shards': shard_status} %}

{% set check_status = salt['saltutil.runner']('plm_solr_runners.checkMigrationStatus', [raw_status]) %}
# job states: https://github.com/apache/solr/blob/main/solr/solrj/src/java/org/apache/solr/client/solrj/response/RequestStatusState.java
# shard states: recovering, active, down, 

{% if check_status.state in ['failed', 'notfound'] %}
{% if shardsMigrationState.update({'shardsMigrationFailed': True}) %}{% endif %}
{% endif %}

{% if check_status.state in ['running', 'submitted'] %}
{% if shardsMigrationState.update({'shardsMigrated': False}) %}{% endif %}
{% endif %}

{% if not check_status.room or not check_status.directory or not check_status.socialmessage %}
{% if shardsMigrationState.update({'shardsMigrated': False}) %}{% endif %}
{% endif %}

{% endfor %}
{% endfor %}

{% if not minions|length %}
{{ pod_name }}_send_failure:
  salt.runner:
    - name: step_callback.send_failure
    - token: {{ taskToken }}
    - error: "failed finding minions for pod {{ pod_name }}"
    - profile: {{ cb_profile }}
{% else %}
{% do salt.log.info('[SUMMARY]: ') %}
{% do salt.log.info({ 'Completed': shardsMigrationState.shardsMigrated,
                   'Failed': shardsMigrationState.shardsMigrationFailed
                 } | json) %}
send_success:
  salt.runner:
    - name: step_callback.send_success
    - token: {{ taskToken }}
    - output: {{ { 'Completed': shardsMigrationState.shardsMigrated,
                   'Failed': shardsMigrationState.shardsMigrationFailed
                 } | json }}
    - profile: {{ cb_profile }}
{% endif %}
