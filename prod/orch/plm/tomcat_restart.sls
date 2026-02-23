{% set payload = salt['pillar.get']('sqs_data', {}) %}
{% set taskToken = payload.get('TaskToken', '') %}
{% set pod_name = payload.get('PodName', '') %}
{% set saltenv = salt['config.get']('env') %}
{% set cb_profile = payload.get('profile', 'pod-scaler') %}
{% set restart_tomcat = payload.get('RestartTomcat', false) %}

{% do salt.log.debug(pod_name) %}

{% if pod_name != '' %}

{% set target = salt['pillar.get']('target', 'G@stype:tomcat and G@pod_name:{pod_name}'.format(pod_name=pod_name)) %}
{% set minions = salt["salt_infra.get_minions"](target, timeout=30) %}

{% if not restart_tomcat %}
skipped_send_success:
  salt.runner:
    - name: step_callback.send_success
    - token: {{ taskToken }}
    - output: {{ {'Minions': minions, 'Skipped': true } | json }}
    - profile: {{cb_profile}}
{% else %}

{% if not minions|length %}
{{ pod_name }}_send_failure:
  salt.runner:
    - name: step_callback.send_failure
    - token: {{ taskToken }}
    - error: "failed finding minions for pod {{ pod_name }}"
    - profile: {{cb_profile}}
{% endif %}

{% for minion in minions %}
{{ minion }}_tomcat_restart:
  salt.state:
    - tgt: '{{ minion }}'
    - tgt_type: glob
    - sls:
        - tomcat.stop
        - tomcat.force_stop
        - tomcat.start
    - saltenv: {{ saltenv }}
{# {{ minion }}_tomcat_wait:
    module.run:
      - name: test.sleep
      - length: 300 #}

{{ minion }}_send_failure:
  salt.runner:
    - name: step_callback.send_failure
    - token: {{ taskToken }}
    - error: "minion {{ minion }} failed orchestration"
    - profile: {{cb_profile}}
    - onfail:
      - salt: {{ minion }}_tomcat_restart
{% endfor %}

send_success:
  salt.runner:
    - name: step_callback.send_success
    - token: {{ taskToken }}
    - output: {{ {'Minions': minions, 'Skipped': false } | json }}
    - profile: {{cb_profile}}
    - require:
{% for minion in minions %} 
      - salt: {{ minion }}_tomcat_restart
{% endfor %}
{% endif %}

{% endif %}
