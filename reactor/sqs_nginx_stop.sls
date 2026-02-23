{% do salt.log.debug(data) %}
{% set message    = data.get('message', '{}') | load_json %}
{% set input      = message.get('Input', {}) %}
{% set task_token = message.get('TaskToken', '')%}
nginx_stop_orchestration:
  runner.state.orchestrate:
    - args:
      - mods: orch.migration.nginx_stop
      - pillar:
          sqs_data: {{ input | json }}
          task_token: {{ task_token }}
