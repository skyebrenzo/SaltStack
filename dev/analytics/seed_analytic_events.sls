{% from 'common/env_vars.sls' import pod_name,pod_defaults,pod_config,stype,hostname,domain,env %}

{% set utils_dir = '/data/utils' %}
{% set target_event_log = '/data/tomcat/logs/symphony-client-events.log' %}
{% set tmp_event_log = '/tmp/symphony-client-events.log' %}
{% set seed_script_dir = 'analytics/seed_files' %}
{% set seed_script = 'analytics/seed.sh' %}
{% set mongo_user = 'mongod' %}
{% set mongo_group = 'mongod' %}
{% set tomcat_user = 'tomcat' %}
{% set client_event_logging_allowed = salt['pillar.get'](pod_defaults + ':client_event_logging_allowed', True)  %}
{% set client_event_logging_allowed = salt['pillar.get'](pod_config + ':client_event_logging_allowed', client_event_logging_allowed)  %}

{% if stype == 'mongo' or 'mongo' in stype and client_event_logging_allowed and env != 'deathstar' %}

  seed_analytic_events_copy_mongo_script:
    file.recurse:
      - name: {{ utils_dir }}/{{ seed_script_dir }}
      - source: salt://{{ seed_script_dir }}
      - user: {{ mongo_user }}
      - group: {{ mongo_group }}

  seed_analytic_events_set_permissions:
    file.directory:
      - name: {{ utils_dir }}/{{ seed_script_dir }}
      - user: {{ mongo_user }}
      - group: {{ mongo_group }}
      - mode: 755
      - recurse:
          - user
          - group
          - mode

  seed_analytic_events_copy_seed_script:
    file.managed:
      - name: {{ utils_dir }}/{{ seed_script }}
      - source: salt://{{ seed_script }}
      - mode: 755
      - user: {{ mongo_user }}
      - group: {{ mongo_group }}

  seed_analytic_events_run_mongo_scripts:
    cmd.run:
      - name: sh {{ utils_dir }}/{{ seed_script }}
      - runas: {{ mongo_user }}
      - env:
            - TMP_EVENT_LOG: {{ tmp_event_log }}
            - SEED_SCRIPT_DIR: {{ utils_dir }}/{{ seed_script_dir }}

  seed_analytic_events_chmod_event_file:
    cmd.run:
      - name: chmod 777 "{{ tmp_event_log }}"
      - runas: {{ mongo_user }}

  seed_analytic_events_copy_events_to_event_log:
    cmd.run:
      - name: cat {{ tmp_event_log }} >> {{ target_event_log }}
      - runas: {{ tomcat_user }}

{% endif %}
