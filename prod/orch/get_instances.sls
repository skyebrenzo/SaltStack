{% set payload = salt['pillar.get']('sqs_data', {}) %}
{% set taskToken = payload.get('TaskToken', '') %}
{% set dataInput = payload.get('Input', {}) %}

sqs_send_success:
  salt.runner:
    - name: step_callback.send_success
    - token: {{ taskToken }}
    - output: {{ salt['defaults.merge']({'Instances': ['i-0c923013cb8a5ad8d', 'i-2']}, dataInput) }}
