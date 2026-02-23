{% set payload = salt['pillar.get']('sqs_data', {}) %}
{% set taskToken = payload.get('TaskToken', '') %}
{% set minions = payload.get('NewMinions', []) %}
{% set cb_profile = payload.get('profile', 'pod-scaler') %}

{% set record_sets = [] %}

{% for minion in minions %}
{% set grains = salt['saltutil.runner']('cache.grains', tgt=minion)[minion] %} 
{% set minion_ip = grains.get('ec2',{}).get('local_ipv4','') %}
{% if record_sets.append({'minion_name': minion, 'minion_ip': minion_ip}) %}{% endif %} 
{% endfor %}

{% if not minions|length %}
no_minion_send_failure:
  salt.runner:
    - name: step_callback.send_failure
    - token: {{ taskToken }}
    - error: "error: no minions provided"
    - profile: {{cb_profile}}
{% else %}
upsert_records:
  salt.runner:
    - name: plm_migration_runners.upsert_r53_records
    - profile: pod-scaler-infra
    - record_sets: {{ record_sets|tojson }}

send_success:
  salt.runner:
    - name: step_callback.send_success
    - token: {{ taskToken }}
    - output: {{ {'Minions': minions, 'MinionsStr': minions | join(",")} | json }}
    - profile: {{ cb_profile }}
    - require:
      - salt: upsert_records

send_failure:
  salt.runner:
    - name: step_callback.send_failure
    - token: {{ taskToken }}
    - error: "error: no minions provided"
    - profile: {{cb_profile}}
    - onfail:
      - salt: upsert_records
{% endif %}
