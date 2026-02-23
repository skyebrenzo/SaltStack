{# Allow client event logging in Mongo #}
{# Client Event Logging variables - pillar values: #}
{#   client_event_logging_allowed #}

{% from 'common/env_vars.sls' import pod_defaults,pod_config,hostname,domain,stype %}
{% from 'mongodb_atlas/config.sls' import mongodb_atlas_active,mongodb_atlas_client_minion,mongodb_atlas_hosts,mongodb_atlas_username,mongodb_atlas_password,mongodb_atlas_replica_set %}

{% set client_event_logging_allowed = salt['pillar.get'](pod_defaults + ':client_event_logging_allowed', True)  %}
{% set client_event_logging_allowed = salt['pillar.get'](pod_config + ':client_event_logging_allowed', client_event_logging_allowed)  %}
{% set mongo_script_jinja = 'client_event_logging_config.jinja' %}
{% set mongo_exe = '/opt/mongo/bin/mongo' %}
{% set utils_dir = '/data/utils' %}

{% set user = 'mongod' %}
{% set group = 'mongod' %}

{% if stype == 'mongo' or 'mongo' in stype or stype == 'mongodb_atlas_client' or 'mongodb_atlas_client' in stype %} #{
config_client_event_logging_mongo_script:
  file.managed:
    - name: {{ utils_dir }}/{{ mongo_script_jinja }}
    - source: salt://release/client_event_logging/files/{{ mongo_script_jinja }}
    - user: {{ user }}
    - group: {{ group }}
    - mode: 755
    - template: jinja
    - defaults:
        isClientEventLoggingAllowed: {{ client_event_logging_allowed }}

{% if mongodb_atlas_active == True and hostname == mongodb_atlas_client_minion %}
config_client_event_logging_run_mongo_script_atlas:
  cmd.run:
    - name: /opt/mongo/bin/mongo mongodb://${MONGODB_ATLAS_HOSTS}/maestro?replicaSet=${MONGODB_ATLAS_REPLICA_SET} --ssl --authenticationDatabase admin --username ${MONGODB_ATLAS_USERNAME} --password ${MONGODB_ATLAS_PASSWORD} {{ utils_dir }}/{{ mongo_script_jinja }}
    - runas: {{ user }}
    - env:
      - MONGODB_ATLAS_ACTIVE: {{ mongodb_atlas_active }}
      - MONGODB_ATLAS_USERNAME: {{ mongodb_atlas_username }}
      - MONGODB_ATLAS_PASSWORD: {{ mongodb_atlas_password }}
      - MONGODB_ATLAS_HOSTS: {{ mongodb_atlas_hosts }}
      - MONGODB_ATLAS_REPLICA_SET: {{ mongodb_atlas_replica_set }}
{% else %}
config_client_event_logging_run_mongo_script:
  cmd.run:
    - name: /opt/mongo/bin/mongo --quiet --ssl --sslAllowInvalidCertificates maestro "{{ utils_dir }}/{{ mongo_script_jinja }}"
    - user: {{ user }}
    - onlyif: |
        [ "{{ hostname }}.{{ domain }}:27017" == $({{ mongo_exe }} localhost:27017/maestro --ssl --sslAllowInvalidCertificates --quiet --eval "db.isMaster().primary") ] ||
        [ "{{ hostname }}:27017" == $({{ mongo_exe }} localhost:27017/maestro --ssl --sslAllowInvalidCertificates --quiet --eval "db.isMaster().primary") ]
{% endif %}
{% endif %}
