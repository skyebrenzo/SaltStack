{% set payload = salt['pillar.get']('sqs_data', {}) %}
{% set taskToken = payload.get('TaskToken', '') %}
{% set pod_name = payload.get('PodName', '') %}
{% set component_type = payload.get('ComponentType', 'null') %}
{% set saltenv = salt['config.get']('env') %}
{% set old_minions = payload.get('OldMinions', []) %}
{% set cb_profile = payload.get('profile', 'pod-scaler') %}

{% do salt.log.debug(pod_name) %}
{% set services = { 'tomcat': 'tomcat', 'hzc': 'hazelcast', 'elk': 'elasticsearch', 'solr': 'solr', 'zk': 'zookeeper', 'null': 'null'} %}

{% if pod_name != '' %}
{% set target = "G@stype:{component_type} and G@pod_name:{pod_name}".format(component_type=services[component_type], pod_name=pod_name) %}
{% set query = "salt -C '{target}' -l quiet -t{timeout} --output txt test.ping".format(target=target, timeout=30) %}
{% set raw_res = salt['cmd.run'](query) %}
{% set all_minions = { 'all': salt['saltutil.runner']('plm_migration_runners.get_minions_output', [raw_res]), 'old': old_minions } %}
{% set minions = salt['saltutil.runner']('plm_migration_runners.get_new_active_minions', [all_minions]) %}

{% if not minions|length %}
{{pod_name}}_send_failure:
  salt.runner:
    - name: step_callback.send_failure
    - token: {{ taskToken }}
    - error: "failed finding minions for pod {{ pod_name }} "
    - profile: {{cb_profile}}
{% else %}
send_success:
  salt.runner:
    - name: step_callback.send_success
    - token: {{ taskToken }}
    - output: {{ {'Minions': minions, 'MinionsStr': minions | join(",")} | json }}
    - profile: {{cb_profile}}
{% endif %}
{% endif %}
