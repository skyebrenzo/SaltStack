{% set minions = salt['pillar.get']('minions', {}) %}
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

{% endfor %}
