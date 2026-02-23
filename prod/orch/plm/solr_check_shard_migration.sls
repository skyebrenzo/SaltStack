{% set payload = salt['pillar.get']('sqs_data', {}) %}
{% set taskToken = payload.get('TaskToken', '') %}
{% set pod_name = payload.get('PodName', '') %}
{% set minions = payload.get('NewMinions', []) %}
{% set request_id = payload.get('RequestId', '') %}
{% set saltenv = salt['config.get']('env') %}
{% set cb_profile = payload.get('profile', 'pod-scaler') %}

{% do salt.log.debug(pod_name) %}
{% set shardsMigrationState = {'shardsMigrated': True, 'shardsMigrationFailed': False} %}

{% for minion in minions %}
{% set rid = '{req_id}-{minion}'.format(req_id=request_id, minion=minion) %}
{% set migration_status = salt['cmd.run']('curl -sk -XGET "https://{host}:8883/solr/admin/collections?action=REQUESTSTATUS&requestid={rid}&wt=json"'.format(host=minions[0], rid=rid)) %}

{% set check_status = salt['saltutil.runner']('plm_solr_runners.checkMigrationStatus', [migration_status]) %}
#states: https://github.com/apache/solr/blob/main/solr/solrj/src/java/org/apache/solr/client/solrj/response/RequestStatusState.java

{% if check_status.state in ['failed', 'notfound'] %}
{% if shardsMigrationState.update({'shardsMigrationFailed': True}) %}{% endif %}
{% endif %}

{% if check_status.state in ['running', 'submitted'] %}
{% if shardsMigrationState.update({'shardsMigrated': False}) %}{% endif %}
{% endif %}
{% endfor %}

{% if not minions|length %}
{{ pod_name }}_send_failure:
  salt.runner:
    - name: step_callback.send_failure
    - token: {{ taskToken }}
    - error: "failed finding minions for pod {{ pod_name }}"
    - profile: {{ cb_profile }}
{% else %}
send_success:
  salt.runner:
    - name: step_callback.send_success
    - token: {{ taskToken }}
    - output: {{ { 'Completed': shardsMigrationState.shardsMigrated,
                   'Failed': shardsMigrationState.shardsMigrationFailed
                 } | json }}
    - profile: {{ cb_profile }}
{% endif %}
