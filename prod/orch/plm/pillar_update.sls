{% set payload = salt['pillar.get']('sqs_data', {}) %}
{% set taskToken = payload.get('TaskToken', '') %}
{% set pod_name = payload.get('PodName', '') %}
{% set minions = payload.get('NewMinions', []) %}
{% set component_type = payload.get('ComponentType', '')%}
{% set saltenv = salt['config.get']('env') %}
{% set cb_profile = payload.get('profile', 'pod-scaler') %}

update_pillar:
    salt.runner:
    - name: plm_migration_runners.update_node_list
    - podLogicalName: {{ pod_name }}
    - minions: {{ minions }}
    - cType: {{ component_type }}
    - env: {{ saltenv }}

send_failure:
  salt.runner:
    - name: step_callback.send_failure
    - token: {{ taskToken }}
    - error: "error: failed to update pillar with new ES node list"
    - profile: {{cb_profile}}
    - onfail: 
      - salt: update_pillar

send_success:
  salt.runner:
    - name: step_callback.send_success
    - token: {{ taskToken }}
    - output: {{ {'Minions': minions } | json }}
    - profile: {{cb_profile}}
    - require: 
      - salt: update_pillar
