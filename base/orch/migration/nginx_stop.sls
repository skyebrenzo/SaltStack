# Usage:
# salt-run state.orch orch.migration.nginx_stop pillar='{sqs_data: {'pod_name': 'sym-cicd11-dev-chat-glb-1', 'drain_index': 1}, task_token: "xyz"}'

{% set saltenv  = salt['config.get']('env') %}
{% set sqs_data = salt['pillar.get']('sqs_data', {}) %}
{% set task_token = salt['pillar.get']('task_token', '') %}
{% set pod_name = sqs_data.get('pod_name', '') %}
{% set pod_aws_account = sqs_data.get('pod-aws-account', 'dev') %}
{% set client   = pod_name.split('-')[0] %}
{% set index    = sqs_data.get('drain_index', 1) %}
{% set target   = '{client}-* and G@pod_name:{pod_name} and G@stype:nginx'.format(client=client, pod_name=pod_name) %}
{% set minions  = salt['salt_infra.get_minions'](target, timeout=30)|sort %}
{% set output   = sqs_data %}

{% if not minions|length %}
step_callback_send_failure:
  salt.runner:
    - name: step_callback.send_failure
    - token: '{{ task_token }}'
    - profile: 'symphony-aws-{{ pod_aws_account }}'
    - error: '{{pod_name}} minions not found'
{% else %}
{% set minion = minions[index-1] %}
{% do output.update({'minion' : minion}) %}

{{minion}}_nginx_stop:
  salt.state:
    - sls: nginx.stop
    - tgt: '{{ minion }}'
    - tgt_type: glob
    - saltenv: {{ saltenv }}
    - timeout: 180
    
step_callback_send_success:
  salt.runner:
    - name: step_callback.send_success
    - token: '{{ task_token }}'
    - profile: 'symphony-aws-{{ pod_aws_account }}'
    - output: {{ output | json }}
    - require:
      - salt: {{minion}}_nginx_stop

step_callback_send_failure:
  salt.runner:
    - name: step_callback.send_failure
    - token: '{{ task_token }}'
    - profile: 'symphony-aws-{{ pod_aws_account }}'
    - error: '{{ minion }} failed to stop nginx'
    - onfail:
      - salt: {{ minion }}_nginx_stop
{% endif %}
