{% set payload = salt['pillar.get']('data', {}) %}
{% set pod_name = payload.get('PodName', '') %}
{% set minions = payload.get('Minions', []) %}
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
            services:
              zookeeper: {{ minions }}
      - reload_pillar: True

#run refresh pillar before using it to run the init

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

{% endfor %}

