{% from 'common/env_vars.sls' import hostname, stype, domain, pod_config, pod_defaults, client_short %}

{# To Run:  #}
{# salt 'sym-infra-dev-chat-glb-3-ause1-all' state.sls release.migrate_client_config saltenv=dev #}

{% set utils_dir = '/data/utils' %}
{% set hotfixes_dir = '/data/utils/hotfixes' %}
{% set mongo_exe = '/opt/mongo/bin/mongo' %}
{% set hotfix_file_source = 'hotfixes/migrate_client_config.jinja' %}
{% set hotfix_file_destination = 'hotfixes/migrate_client_config.js' %}
{% set run_hotfix = 'run_mongo_hotfix.sh' %}
{% set user = 'mongod' %}
{% set group = 'mongod' %}

{% set elb_external = salt['grains.get']('elb_external', 'elbe') %}
{% set elb_internal = salt['grains.get']('elb_internal', 'elbi') %}

{% set sfe_default_theme = salt['pillar.get'](pod_config + ':sfe_default_theme') %}
{% if sfe_default_theme is not defined or sfe_default_theme == '' %}
{% set sfe_default_theme = salt['pillar.get'](pod_defaults + ':sfe_default_theme', 'dark') %}
{% endif %}

{% set addons_enabled_regex = salt['pillar.get'](pod_config + ':addons_enabled_regex', '["./bundles/default.json"]')%}
{% if addons_enabled_regex is not defined or addons_enabled_regex == '' %}
{% set addons_enabled_regex = salt['pillar.get'](pod_defaults + ':addons_enabled_regex', '[]') %}
{% endif %}

{% set addons_regex = salt['pillar.get'](pod_config + ':addons_regex') %}
{% if addons_regex is not defined or addons_regex == '' %}
{% set addons_regex = salt['pillar.get'](pod_defaults + ':addons_regex', '["./bundles/default.json"]') %}
{% endif %}

{% set enable_applications = salt['pillar.get'](pod_config + ':enable_applications') %}
{% if enable_applications is not defined or enable_applications == '' %}
{% set enable_applications = salt['pillar.get'](pod_defaults + ':enable_applications', False) %}
{% endif %}

{% if enable_applications == True %}
{% set enable_applications = 'true' %}
{% else %}
{% set enable_applications = 'false' %}
{% endif %}

{% set enable_presence_picker = salt['pillar.get'](pod_config + ':enable_presence_picker') %}
{% if enable_presence_picker is not defined or enable_presence_picker == '' %}
{% set enable_presence_picker = salt['pillar.get'](pod_defaults + ':enable_presence_picker', True) %}
{% endif %}

{% if enable_presence_picker == True %}
{% set enable_presence_picker = 'true' %}
{% else %}
{% set enable_presence_picker = 'false' %}
{% endif %}

{% set debug_intents = salt['pillar.get'](pod_config + ':debug_intents') %}
{% if debug_intents is not defined or debug_intents == '' %}
{% set debug_intents = salt['pillar.get'](pod_defaults + ':debug_intents', False) %}
{% endif %}

{% if debug_intents == True %}
{% set debug_intents = 'true' %}
{% else %}
{% set debug_intents = 'false' %}
{% endif %}

{% set xpod_search = salt['pillar.get'](pod_config + ':xpod_search') %}
{% if xpod_search is not defined or xpod_search == '' %}
{% set xpod_search = salt['pillar.get'](pod_defaults + ':xpod_search', False) %}
{% endif %}

{% if xpod_search == True %}
{% set xpod_search = 'true' %}
{% else %}
{% set xpod_search = 'false' %}
{% endif %}

{% set enable_analytics = salt['pillar.get'](pod_config + ':enable_analytics') %}
{% if enable_analytics is not defined or enable_analytics == '' %}
{% set enable_analytics = salt['pillar.get'](pod_defaults + ':enable_analytics', True) %}
{% endif %}

{% if enable_analytics == True %}
{% set enable_analytics = 'true' %}
{% else %}
{% set enable_analytics = 'false' %}
{% endif %}

{% set enable_optimal_performance = salt['pillar.get'](pod_config + ':enable_optimal_performance') %}
{% if enable_optimal_performance is not defined or enable_optimal_performance == '' %}
{% set enable_optimal_performance = salt['pillar.get'](pod_defaults + ':enable_optimal_performance', False) %}
{% endif %}

{% if enable_optimal_performance == True %}
{% set enable_optimal_performance = 'true' %}
{% else %}
{% set enable_optimal_performance = 'false' %}
{% endif %}

{% set show_ib = salt['pillar.get'](pod_config + ':show_ib') %}
{% if show_ib is not defined or show_ib == '' %}
{% set show_ib = salt['pillar.get'](pod_defaults + ':show_ib', True) %}
{% endif %}

{% if show_ib == True %}
{% set show_ib = 'true' %}
{% else %}
{% set show_ib = 'false' %}
{% endif %}

{% set enable_read_only_chat = salt['pillar.get'](pod_config + ':enable_read_only_chat') %}
{% if enable_read_only_chat is not defined or enable_read_only_chat == '' %}
{% set enable_read_only_chat = salt['pillar.get'](pod_defaults + ':enable_read_only_chat', True) %}
{% endif %}

{% if enable_read_only_chat == True %}
{% set enable_read_only_chat = 'true' %}
{% else %}
{% set enable_read_only_chat = 'false' %}
{% endif %}

{% set show_monitoring = salt['pillar.get'](pod_config + ':show_monitoring') %}
{% if show_monitoring is not defined or show_monitoring == '' %}
{% set show_monitoring = salt['pillar.get'](pod_defaults + ':show_monitoring', True) %}
{% endif %}

{% if show_monitoring == True %}
{% set show_monitoring = 'true' %}
{% else %}
{% set show_monitoring = 'false' %}
{% endif %}

{% set enable_blast = salt['pillar.get'](pod_config + ':enable_blast') %}
{% if enable_blast is not defined or enable_blast == '' %}
{% set enable_blast = salt['pillar.get'](pod_defaults + ':enable_blast', True) %}
{% endif %}

{% if enable_blast == True %}
{% set enable_blast = 'true' %}
{% else %}
{% set enable_blast = 'false' %}
{% endif %}

{% set disable_keyword_typeahead_ui = salt['pillar.get'](pod_config + ':disable_keyword_typeahead_ui') %}
{% if disable_keyword_typeahead_ui is not defined or disable_keyword_typeahead_ui == '' %}
{% set disable_keyword_typeahead_ui = salt['pillar.get'](pod_defaults + ':disable_keyword_typeahead_ui', True) %}
{% endif %}

{% if disable_keyword_typeahead_ui == True %}
{% set disable_keyword_typeahead_ui = 'true' %}
{% else %}
{% set disable_keyword_typeahead_ui = 'false' %}
{% endif %}

{% set client_url_regex = '\/client' %}
{% set help_url_regex = 'https:\/\/symphony.com\/desktop-app-help\/index.html' %}
{% set webcontroller_url_regex = '\/webcontroller' %}
{% set appstore_url_regex = '\/appstore' %}
{% set relay_url_regex = '\/relay' %}
{% set admin_url_regex = '\/admin-console' %}
{% set login_url_regex = '\/login' %}

{% set content_export_user = salt['pillar.get'](pod_config + ':content_export_user') %}
{% if content_export_user is not defined or content_export_user == '' %}
{% set content_export_user = salt['pillar.get'](pod_defaults + ':content_export_user') %}
{% endif %}
{% if content_export_user is not defined or content_export_user == '' %}
{% set content_export_user = client_short + '-contentexport' %}
{% endif %}

{% set sftp_host = elb_external + '-tools' %}
{% set sftp_port = 22 %}

{% set elb_external_url_regex = 'https:\/\/' + elb_external + '.' + domain %}

{% set enable_self_serve = salt['pillar.get'](pod_config + ':enable_self_serve') %}
{% if enable_self_serve is not defined or enable_self_serve == '' %}
{% set enable_self_serve = salt['pillar.get'](pod_defaults + ':enable_self_serve', True) %}
{% endif %}

{% if enable_self_serve == True %}
{% set enable_self_serve = 'true' %}
{% else %}
{% set enable_self_serve = 'false' %}
{% endif %}

{% if stype == 'mongo' or 'mongo' in stype %}

migrate_client_config_release_mongo_hotfixes_dir:
  file.directory:
    - name: {{ hotfixes_dir }}
    - mode: 755
    - user: {{ user }}
    - group: {{ group }}

migrate_client_config_release_run_mongo_hotfixes_copy_file:
  file.managed:
    - name: {{ utils_dir }}/{{ hotfix_file_destination }}
    - source: salt://release/files/{{ hotfix_file_source }}
    - mode: 755
    - user: {{ user }}
    - group: {{ group }}
    - template: jinja
    - defaults:
      REPLACE_ME_DEFAULT_THEME: {{ sfe_default_theme }}
      REPLACE_ME_ADDONS_ENABLED: {{ addons_enabled_regex }}
      REPLACE_ME_ADDONS: {{ addons_regex }}
      REPLACE_ME_ENABLE_APPLICATIONS: {{ enable_applications }}
      REPLACE_ME_ENABLE_PRESENCE_PICKER: {{ enable_presence_picker }}
      REPLACE_ME_DEBUG_INTENTS: {{ debug_intents }}
      REPLACE_ME_X_POD_SEARCH: {{ xpod_search }}
      REPLACE_ME_ENABLE_ANALYTICS: {{ enable_analytics }}
      REPLACE_ME_ENABLE_OPTIMAL_PERFORMANCE: {{ enable_optimal_performance }}
      REPLACE_ME_SHOW_IB: {{ show_ib }}
      REPLACE_ME_ENABLE_READ_ONLY_CHAT: {{ enable_read_only_chat }}
      REPLACE_ME_SHOW_MONITORING: {{ show_monitoring }}
      REPLACE_ME_ENABLE_BLAST_MODULE: {{ enable_blast }}
      REPLACE_ME_DISABLE_KEYWORD_TYPEAHEAD_UI: {{ disable_keyword_typeahead_ui }}
      REPLACE_ME_CLIENT_URL: {{ client_url_regex }}
      REPLACE_ME_HELP_URL: {{ help_url_regex }}
      REPLACE_ME_WEBCONTROLLER_URL: {{ webcontroller_url_regex }}
      REPLACE_ME_APPSTORE_URL: {{ appstore_url_regex }}
      REPLACE_ME_RELAY_URL: {{ relay_url_regex }}
      REPLACE_ME_ADMIN_URL: {{ admin_url_regex }}
      REPLACE_ME_LOGIN_URL: {{ login_url_regex }}
      REPLACE_ME_CONTENTEXPORT_USERNAME: {{ content_export_user }}
      REPLACE_ME_CONTENTEXPORT_SFTP_HOST: {{ sftp_host }}
      REPLACE_ME_CONTENTEXPORT_SFTP_PORT: {{ sftp_port }}
      REPLACE_ME_SSO_TEST_URL: {{ elb_external_url_regex }}
      REPLACE_ME_SSO_ENTITY_ID_URL: {{ elb_external_url_regex }}
      REPLACE_ME_SSO_ACS_URL: {{ elb_external_url_regex }}
      REPLACE_ME_ENABLE_SELF_SERVE: {{ enable_self_serve }}

migrate_client_config_release_run_mongo_hotfix_sh:
  file.managed:
    - name: {{ utils_dir }}/{{ run_hotfix }}
    - source: salt://release/files/{{ run_hotfix }}
    - mode: 755
    - user: {{ user }}
    - group: {{ group }}

migrate_client_config_release_run_mongo_scripts_sh_run:
  cmd.run:
    - name: sh {{ utils_dir }}/{{ run_hotfix }} {{ utils_dir }}/{{ hotfix_file_destination }}
    - runas: {{ user }}
    - onlyif: |
        [ "{{ hostname }}.{{ domain }}:27017" == $({{ mongo_exe }} $(hostname):27017/maestro --ssl --sslAllowInvalidCertificates --quiet --eval "db.isMaster().primary") ] ||
        [ "{{ hostname }}:27017" == $({{ mongo_exe }} $(hostname):27017/maestro --ssl --sslAllowInvalidCertificates --quiet --eval "db.isMaster().primary") ]

{% endif %}
