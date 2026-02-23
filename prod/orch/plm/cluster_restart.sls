{% set payload = salt['pillar.get']('sqs_data', {}) %}
{% set taskToken = payload.get('TaskToken', '') %}
{% set pod_name = payload.get('PodName', '') %}
{% set new_minions = payload.get('NewMinions', []) %}
{% set saltenv = salt['config.get']('env') %}
{% set cb_profile = payload.get('profile', 'pod-scaler') %}

{% do salt.log.debug(pod_name) %}

{% if pod_name != '' %}

{% set pillar_pod = salt.saltutil.runner('pillar.show_pillar', minion=new_minions[0]) %}
{% set pod_vanity = pillar_pod[pod_name].get('vanity_name') %}
    

{% if not new_minions|length %}
{{ pod_name }}_send_failure:
  salt.runner:
    - name: step_callback.send_failure
    - token: {{ taskToken }}
    - error: "failed finding minions for pod {{ pod_name }}"
    - profile: {{cb_profile}}
{% endif %}

{{ pod_name }}_zookeeper_reconfig:
  salt.state:
    - tgt: 'G@stype:zookeeper and G@pod_name:{{pod_name}}'
    - tgt_type: compound
    - sls:
        - zk.reload
    - saltenv: {{ saltenv }}

{{ pod_name }}_hadoop_start:
  salt.state:
    - tgt: 'G@stype:hslave and G@pod_name:{{pod_name}}'
    - tgt_type: compound
    - sls:
        - hadoop.hbase_config
        - hadoop.hadoop_config
        - hadoop.start
    - saltenv: {{ saltenv }}

 
{{ pod_name }}_solr_start:
  salt.state:
    - tgt: 'G@stype:solr and G@pod_name:{{pod_name}}'
    - tgt_type: compound
    - sls:
        - solr.config
        - solr.start
    - saltenv: {{ saltenv }}

{{ pod_name }}_solr_wait:
    module.run:
      - name: test.sleep
      - length: 30
   

{{ pod_name }}_wenger_start:
  salt.state:
    - tgt: 'G@stype:tomcat and G@pod_name:{{pod_name}}'
    - tgt_type: compound
    - sls:
        - wenger.install
    - saltenv: {{ saltenv }}
    - require:
      - salt: {{ pod_name }}_hadoop_start


{{ pod_name }}_tomcat_start:
  salt.state:
    - tgt: 'G@stype:tomcat and G@pod_name:{{pod_name}}'
    - tgt_type: compound
    - sls:
        - tomcat.config
        - tomcat.start
    - saltenv: {{ saltenv }}
    - require:
      - salt: {{ pod_name }}_hadoop_start


{{ pod_name }}_send_failure:
  salt.runner:
    - name: step_callback.send_failure
    - token: {{ taskToken }}
    - error: "minion {{ pod_name }} failed orchestration"
    - profile: {{cb_profile}}
    - onfail:
      - salt: {{ pod_name }}_hadoop_start

{% set Healthy = salt['cmd.shell']("curl -sk https://{0}:8443/webcontroller/HealthCheck | grep -c false".format(new_minions[0])) %}
{% if Healthy == 0 %}
{% set is_healthy = true %}
{% else %}
{% set is_healthy = false %}
{% endif %}
send_success:
  salt.runner:
    - name: step_callback.send_success
    - token: {{ taskToken }}
    - output: {{ {'Minions': new_minions, 'Healthy': is_healthy } | json }}    
    - profile: {{cb_profile}}
    - require:
      - salt: {{ pod_name }}_tomcat_start

{% endif %}


