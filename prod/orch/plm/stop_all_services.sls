{% set payload = salt['pillar.get']('sqs_data', {}) %}
{% set taskToken = payload.get('TaskToken', '') %}
{% set pod_name = payload.get('PodName', '') %}
{% set saltenv = salt['config.get']('env') %}
{% set cb_profile = payload.get('profile', 'pod-scaler') %}

{% do salt.log.debug(pod_name) %}

{% if pod_name != '' %}

{{ pod_name }}_tomcat_stop:
  salt.state:
    - tgt: 'G@stype:tomcat and G@pod_name:{{pod_name}}'
    - tgt_type: compound
    - sls:
        - tomcat.stop
        - tomcat.force_stop
    - saltenv: {{ saltenv }}
{{ pod_name }}_tomcat_wait:
    module.run:
      - name: test.sleep
      - length: 30


{{ pod_name }}_solr_stop:
  salt.state:
    - tgt: 'G@stype:solr and G@pod_name:{{pod_name}}'
    - tgt_type: compound
    - sls:
        - solr.stop
    - saltenv: {{ saltenv }}
{{ pod_name }}_solr_wait:
    module.run:
      - name: test.sleep
      - length: 30

{{ pod_name }}_hadoop_stop:
  salt.state:
    - tgt: 'G@stype:hslave and G@pod_name:{{pod_name}}'
    - tgt_type: compound
    - sls:
        - hadoop.stop
    - saltenv: {{ saltenv }}



{{ pod_name }}_tomcat_send_failure:
  salt.runner:
    - name: step_callback.send_failure
    - token: {{ taskToken }}
    - error: "minion {{ pod_name }} failed orchestration"
    - profile: {{cb_profile}}
    - onfail:
      - salt: {{ pod_name }}_tomcat_stop


send_success:
  salt.runner:
    - name: step_callback.send_success
    - token: {{ taskToken }}
    - profile: {{cb_profile}}
    - output: {{ {'ServiceStopped': true } | json }}    
    - require:
      - salt: {{ pod_name }}_tomcat_stop    

{% endif %}