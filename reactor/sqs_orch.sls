{% do salt.log.debug(data) %}
{% set message = data.get('message', '{}') | load_json %}
{% set saltenv = salt['config.get']('env') %}
{% if message.get('Orch') %}
run_salt_orchestration:
  runner.state.orchestrate:
    - args:
        - mods: {{ message.get('Orch') }}
        - pillar:
            sqs_data: {{ message | json }}
        - saltenv: {{ message.get('Env', saltenv) }}
{% endif %}
