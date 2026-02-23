{% set payload = salt['pillar.get']('sqs_data', {}) %}
{% set taskToken = payload.get('TaskToken', '') %}
{% set pod_name = payload.get('PodName', '') %}
{% set saltenv = salt['config.get']('env') %}
{% set old_minions = payload.get('OldMinions', []) %}
{% set cb_profile = payload.get('profile', 'pod-scaler') %}

{% do salt.log.debug(pod_name) %}

{% if pod_name != '' %}
{% set minions = payload.get('NewMinions') %}

{% set grains = salt['saltutil.runner']('cache.grains', tgt=minions[0])[minions[0]] %} 
{% set minion_ip = grains.get('ec2',{}).get('local_ipv4','') %}

{% set healthMsg = salt['cmd.run']('curl -sk -XGET {0}:9200/_cluster/health'.format(minion_ip)) %}

check_health:
    salt.runner:
    - name: plm_elk_runners.checkHealth
    - healthMsg: {{ healthMsg }}

send_failure:
  salt.runner:
    - name: step_callback.send_failure
    - token: {{ taskToken }}
    - error: "error: failed to update pillar with new ES node list"
    - profile: {{cb_profile}}
    - onfail: 
      - salt: check_health

send_success:
  salt.runner:
    - name: step_callback.send_success
    - token: {{ taskToken }}
    - output: {{ {'Minions': minions } | json }}
    - profile: {{cb_profile}}
    - require:
      - salt: check_health

{% endif %} 
