{% set payload = salt['pillar.get']('sqs_data', {}) %}
{% set taskToken = payload.get('TaskToken', '') %}
{% set minions = payload.get('NewMinions', []) %}
{% set cb_profile = payload.get('profile', 'pod-scaler') %}

{% for minion in minions %}

{% set grains = salt['saltutil.runner']('cache.grains', tgt=minion)[minion] %} 
{% set minion_ip = grains.get('ec2',{}).get('local_ipv4','') %}

{{ minion }}_route53_record:
  boto3_route53.rr_present:
    - Name: {{ minion }}.symphony.com.
    - PrivateZone: True
    - ResourceRecords:
      - {{ minion_ip }}
    - DomainName: symphony.com.
    - TTL: 60
    - Type: A
    - region: us-east-1
    - profile: pod-scaler-infra

{{ minion }}_send_failure:
  salt.runner:
    - name: step_callback.send_failure
    - token: {{ taskToken }}
    - error: "minion {{ minion }} failed orchestration"
    - profile: {{ cb_profile }}
    - onfail:
      - boto3_route53: {{ minion }}_route53_record
{% endfor %}

{% if not minions|length %}
send_failure:
  salt.runner:
    - name: step_callback.send_failure
    - token: {{ taskToken }}
    - error: "error: no minions provided"
    - profile: {{cb_profile}}
{% else %}
send_success:
  salt.runner:
    - name: step_callback.send_success
    - token: {{ taskToken }}
    - output: {{ {'Minions': minions, 'MinionsStr': minions | join(",")} | json }}
    - profile: {{ cb_profile }}
    - require:
{% for minion in minions %} 
      - boto3_route53: {{ minion }}_route53_record
{% endfor %}
{% endif %}
