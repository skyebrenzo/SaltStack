{% set payload = salt['pillar.get']('sqs_data', {}) %}
{% set taskToken = payload.get('TaskToken', '') %}
{% set pod_name = payload.get('PodName', '') %}
{% set old_minions = payload.get('OldMinions', []) %}
{% set saltenv = salt['config.get']('env') %}
{% set cb_profile = payload.get('profile', 'pod-scaler') %}

{% do salt.log.debug(pod_name) %}
{{ pod_name }}_zk_version:
  file.serialize:
      - name: /srv/pillar/{{saltenv}}/pods/{{pod_name}}.sls
      - formatter: yaml
      - merge_if_exists: True
      - create: False
      - backup: /srv/pillar/{{saltenv}}/pods/{{pod_name}}_sls_backup
      - serializer_opts:
        - explicit_start: True
        - default_flow_style: False
        - indent: 2
      - dataset:
          {{ pod_name }}:
            service_zookeeper_vers: '1:3.7.1-1'
      - reload_pillar: True

{% for minion in old_minions %}
{{ minion }}_update_node:
  salt.state:
    - tgt: '{{ minion }}'
    - tgt_type: glob
    - sls: zk.init
    - saltenv: {{ saltenv }}
    - reload_pillar: True
    - pillar:
        service_zookeeper_vers: '1:3.7.1-1'

{{ minion }}_config_state:
  salt.state:
    - tgt: '{{ minion }}'
    - tgt_type: glob
    - sls: zk.config
    - saltenv: {{ saltenv }}
    - reload_pillar: True
    - pillar:
        service_zookeeper_vers: '1:3.7.1-1'

{{ minion }}_restart_node:
  salt.state:
    - tgt: '{{ minion }}'
    - tgt_type: glob
    - sls: zk.restart
    - saltenv: {{ saltenv }}
    - onchanges:
      - salt: {{minion}}_update_node
{% endfor %}

{% set current_version_bool = salt['cmd.run']('echo srvr | nc {minion} 2181 | grep 3.7.1 -c'.format(minion=old_minions[0])) %}

{% if not current_version_bool %}
send_failure:
  salt.runner:
    - name: step_callback.send_failure
    - token: {{ taskToken }}
    - error: "error: no minions provided or update failed to propergate, try manually"
    - profile: {{ cb_profile }}
{% else %}
send_success:
  salt.runner:
    - name: step_callback.send_success
    - token: {{ taskToken }}
    - output: {{ {'Minions': old_minions } | json }}
    - profile: {{ cb_profile }}
    - require:
{% for minion in old_minions %}
      - salt: {{ minion }}_update_node
{% endfor %}
{% endif %}
