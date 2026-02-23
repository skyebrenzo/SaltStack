{% from 'common/env_vars.sls' import cloud_provider,env,stype,pod_defaults,pod_config %}
{% from 'ensemble/common/env_vars.sls' import ldap_host %}

{% set user = pillar['ensemble']['rapi']['user'] %}
{% set group = pillar['ensemble']['rapi']['group'] %}
{% set conf_dir = pillar['ensemble']['rapi']['conf_dir'] %}
{% set install_dir = pillar['ensemble']['rapi']['install_dir'] %}
{% set internal_api_port = pillar['ensemble']['rapi']['internal_api_port'] %}
{% set internal_api_host = pillar['ensemble']['rapi']['internal_api_host'] %}
{% set ldap_port = pillar['ensemble']['ds']['ldap_port'] %}

{% set system_auth_key = salt['pillar.get']('directory_key', '') %}
{% set dir_api_server_opts = salt['pillar.get'](pod_defaults + ':dir_api_server_opts', '') %}
{% set dir_api_server_opts = salt['pillar.get'](pod_config + ':dir_api_server_opts', dir_api_server_opts) %}


ensemble_rapi_service:
  file.managed:
    - name: /etc/systemd/system/markit-directory-api.service
    - source: salt://ensemble/rapi/files/directory-api-service.jinja
    - template: jinja
    - defaults:
        dir_api_server_opts: {{ dir_api_server_opts }}
        env: {{ env }}
        cloud_provider: {{ cloud_provider }}

ensemble_rapi_config_unboundid_properties:
  file.managed:
    - name: {{ conf_dir }}/unboundid.properties
    - source: salt://ensemble/rapi/files/unboundid.properties
    - user: {{ user }}
    - group: {{ group }}
    - mode: 755
    - template: jinja
    - defaults:
        ldap_host: {{ ldap_host }}
        ldap_ports: {{ ldap_port }}
    - listen_in:
        - service: markit-directory-api

ensemble_rapi_config_internal_api_properties:
  file.managed:
    - name: {{ conf_dir }}/internal-api.properties
    - source: salt://ensemble/rapi/files/internal-api.properties
    - user: {{ user }}
    - group: {{ group }}
    - mode: 755
    - template: jinja
    - defaults:
        internal_api_host: {{ internal_api_host }}
        internal_api_port: {{ internal_api_port  }}
    - listen_in:
        - service: markit-directory-api

ensemble_rapi_config_directory_api_properties:
  file.managed:
    - name: {{ conf_dir }}/directory-api.properties
    - source: salt://ensemble/rapi/files/directory-api.properties
    - user: {{ user }}
    - group: {{ group }}
    - mode: 755
    - template: jinja
    - defaults:
        system_auth_key: {{ system_auth_key }}
    - listen_in:
        - service: markit-directory-api

# TODO needs to be fixed in rpm
# defined in /data/markit-directory-api/config/logback.xml
ensemble_rapi_var_log_symlink:
  file.symlink:
    - name: /var/log/markit-directory-api
    - target: {{ install_dir }}/logs
