{#
 # Description
 #   - this state configures the Symphony Front End content files
 #   - this state needs to run AFTER the front end RPMs are installed
 #   - this state replaces string tokens (e.g. REPLACE_ME_POD_ID) with real values
 #
 # WARNING
 #   - use real boolean values for toggle flags from pillars (not stringized booleans)
 #   - for example use True or False for flags like 'enable_analytics'
 #   - use True or False as the default value in the pillar.get call (not 'true' or 'false')
 #   - lowercase works (e.g. true or false), but use True / False to avoid confusion
 #   - if a flag is True, then reset flag to a string 'true' for use in sed/regex replacement
-#}

{% from 'common/env_vars.sls' import env,old_pod,client_short,pod_region,pod_id,pod_defaults,pod_config,hostname,domain,stype%}

{% set tomcat_dir = '/data/tomcat' %}
{% set sfe_dir = '/data/tomcat/frontend' %}
{% set user = 'tomcat' %}
{% set group = 'tomcat' %}

{% set elb_external = salt['grains.get']('elb_external', 'elbe') %}
{% set elb_internal = salt['grains.get']('elb_internal', 'elbi') %}

{% set sftp_host = elb_external + '-tools' %}

{% set base_url_regex = 'https:\/\/' + hostname + '.' + domain %}

#Set external url according to environment
{% if env == 'dev' or env == 'qa' %}
  {% set elb_external_url_regex = 'https:\/\/' + elb_external + '.' + env + '.' + domain %}
{% else %}
  {% set elb_external_url_regex = 'https:\/\/' + elb_external + '.' + domain %}
{% endif %}

{% set elb_internal_url_regex = 'https:\/\/' + elb_internal + '.' + domain %}
{% set admin_help_url_regex = 'https:\/\/resources.symphony.com\/admin-help\/index.html' %}
{% set help_url_regex = 'https:\/\/symphony.com\/desktop-app-help\/index.html' %}
{% set admin_url_regex = '\/admin-console' %}
{% set login_url_regex = '\/login' %}
{% set client_url_regex = '\/' %}
{% set relay_url_regex = '\/relay' %}
{% set webcontroller_url_regex = '\/webcontroller' %}
{% set appstore_url_regex = '\/appstore' %}


{% set content_export_user = salt['pillar.get'](pod_config + ':content_export_user') %}
{% if content_export_user is not defined or content_export_user == '' %}
{% set content_export_user = salt['pillar.get'](pod_defaults + ':content_export_user') %}
{% endif %}
{% if content_export_user is not defined or content_export_user == '' %}
{% set content_export_user = client_short + '-contentexport' %}
{% endif %}

{% set public_pod = salt['pillar.get'](pod_config + ':public_pod') %}
{% if public_pod is not defined or public_pod == '' %}
{% set public_pod = salt['pillar.get'](pod_defaults + ':public_pod', False) %}
{% endif %}

{% if public_pod == True  %}
{% set public_pod = 'true' %}
{% else %}
{% set public_pod = 'false' %}
{% endif %}

{% set enable_email_notifications = salt['pillar.get'](pod_config + ':enable_email_notifications') %}
{% if enable_email_notifications is not defined or enable_email_notifications == '' %}
{% set enable_email_notifications = salt['pillar.get'](pod_defaults + ':enable_email_notifications', True) %}
{% endif %}

{% if enable_email_notifications == True %}
{% set enable_email_notifications = 'true' %}
{% else %}
{% set enable_email_notifications = 'false' %}
{% endif %}

{% set enable_self_serve = salt['pillar.get'](pod_config + ':enable_self_serve') %}
{% if enable_self_serve is not defined or enable_self_serve == '' %}
{% set enable_self_serve = salt['pillar.get'](pod_defaults + ':enable_self_serve', True) %}
{% endif %}

{% if enable_self_serve == True %}
{% set enable_self_serve = 'true' %}
{% else %}
{% set enable_self_serve = 'false' %}
{% endif %}

{% set enable_shared_accounts = 'true' %}

{% set enable_ib_exception_workflow = salt['pillar.get'](pod_config + ':enable_ib_exception_workflow') %}
{% if enable_ib_exception_workflow is not defined or enable_ib_exception_workflow == '' %}
{% set enable_ib_exception_workflow = salt['pillar.get'](pod_defaults + ':enable_ib_exception_workflow', False) %}
{% endif %}

{% if enable_ib_exception_workflow == True %}
{% set enable_ib_exception_workflow = 'true' %}
{% else %}
{% set enable_ib_exception_workflow = 'false' %}
{% endif %}

{% set disable_crypto = 'false' %}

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

{% set debug_intents = salt['pillar.get'](pod_config + ':debug_intents') %}
{% if debug_intents is not defined or debug_intents == '' %}
{% set debug_intents = salt['pillar.get'](pod_defaults + ':debug_intents', False) %}
{% endif %}

{% if debug_intents == True %}
{% set debug_intents = 'true' %}
{% else %}
{% set debug_intents = 'false' %}
{% endif %}

{% set exclude_messages_in_conversations_api = salt['pillar.get'](pod_config + ':exclude_messages_in_conversations_api') %}
{% if exclude_messages_in_conversations_api is not defined or exclude_messages_in_conversations_api == '' %}
{% set exclude_messages_in_conversations_api = salt['pillar.get'](pod_defaults + ':exclude_messages_in_conversations_api', False) %}
{% endif %}

{% if exclude_messages_in_conversations_api == True %}
{% set exclude_messages_in_conversations_api = 'true' %}
{% else %}
{% set exclude_messages_in_conversations_api = 'false' %}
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

{% set enable_encrypted_media = salt['pillar.get'](pod_config + ':enable_encrypted_media') %}
{% if enable_encrypted_media is not defined or enable_encrypted_media == '' %}
{% set enable_encrypted_media = salt['pillar.get'](pod_defaults + ':enable_encrypted_media', True) %}
{% endif %}

{% if enable_encrypted_media == True  %}
{% set enable_encrypted_media = 'true' %}
{% else %}
{% set enable_encrypted_media = 'false' %}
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


{% set disable_inline_image = salt['pillar.get'](pod_config + ':disable_inline_image') %}
{% if disable_inline_image is not defined or disable_inline_image == '' %}
  {% set disable_inline_image = salt['pillar.get'](pod_defaults + ':disable_inline_image', True) %}
{% endif %}

{% if disable_inline_image == True %}
  {% set disable_inline_image = 'true' %}
{% else %}
  {% set disable_inline_image = 'false' %}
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


{% set enable_enhanced_theme = salt['pillar.get'](pod_config + ':enable_enhanced_theme') %}
{% if enable_enhanced_theme is not defined or enable_enhanced_theme == '' %}
{% set enable_enhanced_theme = salt['pillar.get'](pod_defaults + ':enable_enhanced_theme', False) %}
{% endif %}

{% if enable_enhanced_theme == True %}
{% set enable_enhanced_theme = 'true' %}
{% else %}
{% set enable_enhanced_theme  = 'false' %}
{% endif %}

{% set enable_client_side_cache = salt['pillar.get'](pod_config + ':enable_client_side_cache') %}
{% if enable_client_side_cache is not defined or enable_client_side_cache == '' %}
{% set enable_client_side_cache = salt['pillar.get'](pod_defaults + ':enable_client_side_cache', False) %}
{% endif %}

{% if enable_client_side_cache == True %}
{% set enable_client_side_cache = 'true' %}
{% else %}
{% set enable_client_side_cache  = 'false' %}
{% endif %}


{% set enable_chrome_redux_devtools = salt['pillar.get'](pod_config + ':enable_chrome_redux_devtools') %}
{% if enable_chrome_redux_devtools is not defined or enable_chrome_redux_devtools == '' %}
{% set enable_chrome_redux_devtools = salt['pillar.get'](pod_defaults + ':enable_chrome_redux_devtools', False) %}
{% endif %}

{% if enable_chrome_redux_devtools == True %}
{% set enable_chrome_redux_devtools = 'true' %}
{% else %}
{% set enable_chrome_redux_devtools  = 'false' %}
{% endif %}



{% if stype == 'tomcat' or 'tomcat' in stype %}

symphony_fix_sfe_dir:
  file.directory:
    - name: {{ sfe_dir }}
    - runas: {{ user }}
    - group: {{ group }}
    - mode: 755

symphony_fix_sfe_sftp_user:
  cmd.run:
    - name: grep -rl 'REPLACE_ME_CONTENTEXPORT_USERNAME' . | xargs sed -i 's/REPLACE_ME_CONTENTEXPORT_USERNAME/{{ content_export_user }}/g'; echo
    - runas: {{ user }}
    - cwd: {{ sfe_dir }}

symphony_fix_sfe_sftp_host:
  cmd.run:
    - name: grep -rl 'REPLACE_ME_CONTENTEXPORT_SFTP_HOST' . | xargs sed -i 's/REPLACE_ME_CONTENTEXPORT_SFTP_HOST/{{ sftp_host }}.{{ domain }}/g'; echo
    - runas: {{ user }}
    - cwd: {{ sfe_dir }}

symphony_fix_sfe_sftp_port:
  cmd.run:
    - name: grep -rl 'REPLACE_ME_CONTENTEXPORT_SFTP_PORT' . | xargs sed -i 's/REPLACE_ME_CONTENTEXPORT_SFTP_PORT/22/g'; echo
    - runas: {{ user }}
    - cwd: {{ sfe_dir }}

symphony_fix_sfe_sso_test_url:
  cmd.run:
    - name: grep -rl 'REPLACE_ME_SSO_TEST_URL' . | xargs sed -i 's/REPLACE_ME_SSO_TEST_URL/{{ elb_external_url_regex }}\/login\/sso\/initsso\?RelayState=testsso/g'; echo
    - runas: {{ user }}
    - cwd: {{ sfe_dir }}

symphony_fix_sfe_sso_entity_url:
  cmd.run:
    - name: grep -rl 'REPLACE_ME_SSO_ENTITY_ID_URL' . | xargs sed -i 's/REPLACE_ME_SSO_ENTITY_ID_URL/{{ elb_external_url_regex }}/g'; echo
    - runas: {{ user }}
    - cwd: {{ sfe_dir }}

symphony_fix_sfe_sso_acs_url:
  cmd.run:
    - name: grep -rl 'REPLACE_ME_SSO_ACS_URL' . | xargs sed -i 's/REPLACE_ME_SSO_ACS_URL/{{ elb_external_url_regex }}\/login\/sso\/acs/g'; echo
    - runas: {{ user }}
    - cwd: {{ sfe_dir }}

symphony_fix_sfe_companyid_var:
  cmd.run:
    - name: grep -rl 'REPLACE_ME_COMPANY_ID' . | xargs sed -i 's/REPLACE_ME_COMPANY_ID/{{ client_short }}/g'; echo
    - runas: {{ user }}
    - cwd: {{ sfe_dir }}

symphony_fix_sfe_client_var:
  cmd.run:
    - name: grep -rl 'REPLACE_ME_CLIENT_URL' . | xargs sed -i 's/REPLACE_ME_CLIENT_URL/{{ client_url_regex }}/g'; echo
    - runas: {{ user }}
    - cwd: {{ sfe_dir }}

symphony_fix_sfe_help_url:
  cmd.run:
    - name: grep -rl 'REPLACE_ME_HELP_URL' . | xargs sed -i 's/REPLACE_ME_HELP_URL/{{ help_url_regex }}/g'; echo
    - runas: {{ user }}
    - cwd: {{ sfe_dir }}

symphony_fix_sfe_web_url:
  cmd.run:
    - name: grep -rl 'REPLACE_ME_WEBCONTROLLER_URL' . | xargs sed -i 's/REPLACE_ME_WEBCONTROLLER_URL/{{ webcontroller_url_regex }}/g'; echo
    - runas: {{ user }}
    - cwd: {{ sfe_dir }}

symphony_fix_sfe_appstore_url:
  cmd.run:
    - name: grep -rl 'REPLACE_ME_APPSTORE_URL' . | xargs sed -i 's/REPLACE_ME_APPSTORE_URL/{{ appstore_url_regex }}/g'; echo
    - runas: {{ user }}
    - cwd: {{ sfe_dir }}

symphony_fix_sfe_relay_url:
  cmd.run:
    - name: grep -rl 'REPLACE_ME_RELAY_URL' . | xargs sed -i 's/REPLACE_ME_RELAY_URL/{{ relay_url_regex }}/g'; echo
    - runas: {{ user }}
    - cwd: {{ sfe_dir }}

symphony_fix_sfe_admin_url:
  cmd.run:
    - name: grep -rl 'REPLACE_ME_ADMIN_URL' . | xargs sed -i 's/REPLACE_ME_ADMIN_URL/{{ admin_url_regex }}/g'; echo
    - runas: {{ user }}
    - cwd: {{ sfe_dir }}

symphony_fix_sfe_login_url:
  cmd.run:
    - name: grep -rl 'REPLACE_ME_LOGIN_URL' . | xargs sed -i 's/REPLACE_ME_LOGIN_URL/{{ login_url_regex }}/g'; echo
    - runas: {{ user }}
    - cwd: {{ sfe_dir }}

symphony_fix_sfe_pod_id:
  cmd.run:
    - name: grep -rl 'REPLACE_ME_POD_ID' . | xargs sed -i 's/REPLACE_ME_POD_ID/{{ pod_id }}/g'; echo
    - runas: {{ user }}
    - cwd: {{ sfe_dir }}

symphony_fix_sfe_public_pod:
  cmd.run:
    - name: grep -rl 'REPLACE_ME_PUBLIC_POD' . | xargs sed -i 's/REPLACE_ME_PUBLIC_POD/{{ public_pod }}/g'; echo
    - pattern: <REPLACE_ME_PUBLIC_POD>
    - runas: {{ user }}
    - cwd: {{ sfe_dir }}

symphony_fix_sfe_enable_email_notifications:
  cmd.run:
    - name: grep -rl 'REPLACE_ME_ENABLE_EMAIL_NOTIFICATIONS' . | xargs sed -i 's/REPLACE_ME_ENABLE_EMAIL_NOTIFICATIONS/{{ enable_email_notifications }}/g'; echo
    - runas: {{ user }}
    - cwd: {{ sfe_dir }}

symphony_fix_sfe_enable_self_serve:
  cmd.run:
    - name: grep -rl 'REPLACE_ME_ENABLE_SELF_SERVE' . | xargs sed -i 's/REPLACE_ME_ENABLE_SELF_SERVE/{{ enable_self_serve }}/g'; echo
    - runas: {{ user }}
    - cwd: {{ sfe_dir }}

symphony_fix_sfe_enable_shared_accounts:
  cmd.run:
    - name: grep -rl 'REPLACE_ME_ENABLE_SHARED_ACCOUNTS' . | xargs sed -i 's/REPLACE_ME_ENABLE_SHARED_ACCOUNTS/{{ enable_shared_accounts }}/g'; echo
    - runas: {{ user }}
    - cwd: {{ sfe_dir }}

symphony_fix_sfe_ib_exception_workflow:
  cmd.run:
    - name: grep -rl 'REPLACE_ME_ENABLE_IB_EXCEPTION_WORKFLOW' . | xargs sed -i 's/REPLACE_ME_ENABLE_IB_EXCEPTION_WORKFLOW/{{ enable_ib_exception_workflow }}/g'; echo
    - runas: {{ user }}
    - cwd: {{ sfe_dir }}

symphony_fix_sfe_disable_crypto:
  cmd.run:
    - name: grep -rl 'REPLACE_ME_DISABLE_CRYPTO' . | xargs sed -i 's/REPLACE_ME_DISABLE_CRYPTO/{{ disable_crypto }}/g'; echo
    - runas: {{ user }}
    - cwd: {{ sfe_dir }}

symphony_fix_sfe_default_theme:
  cmd.run:
    - name: grep -rl 'REPLACE_ME_DEFAULT_THEME' . | xargs sed -i 's/REPLACE_ME_DEFAULT_THEME/{{ sfe_default_theme }}/g'; echo
    - runas: {{ user }}
    - cwd: {{ sfe_dir }}

symphony_fix_sfe_enable_addons:
  cmd.run:
    - name: grep -rl 'REPLACE_ME_ADDONS_ENABLED' . | xargs sed -i 's|REPLACE_ME_ADDONS_ENABLED|{{ addons_enabled_regex }}|g'; echo
    - runas: {{ user }}
    - cwd: {{ sfe_dir }}

symphony_fix_sfe_addons:
  cmd.run:
    - name: grep -rl 'REPLACE_ME_ADDONS' . | xargs sed -i 's|REPLACE_ME_ADDONS|{{ addons_regex }}|g'; echo
    - runas: {{ user }}
    - cwd: {{ sfe_dir }}

symphony_fix_sfe_enable_applications:
  cmd.run:
    - name: grep -rl 'REPLACE_ME_ENABLE_APPLICATIONS' . | xargs sed -i 's/REPLACE_ME_ENABLE_APPLICATIONS/{{ enable_applications }}/g'; echo
    - runas: {{ user }}
    - cwd: {{ sfe_dir }}

symphony_fix_sfe_enable_presence_picker:
  cmd.run:
    - name: grep -rl 'REPLACE_ME_ENABLE_PRESENCE_PICKER' . | xargs sed -i 's/REPLACE_ME_ENABLE_PRESENCE_PICKER/{{ enable_presence_picker }}/g'; echo
    - runas: {{ user }}
    - cwd: {{ sfe_dir }}

symphony_fix_sfe_debug_intents:
  cmd.run:
    - name: grep -rl 'REPLACE_ME_DEBUG_INTENTS' . | xargs sed -i 's/REPLACE_ME_DEBUG_INTENTS/{{ debug_intents }}/g'; echo
    - runas: {{ user }}
    - cwd: {{ sfe_dir }}

symphony_fix_sfe_exclude_messages_in_conversations_api:
  cmd.run:
    - name: grep -rl 'REPLACE_ME_EXCLUDE_MESSAGES_IN_CONVERSATIONS_API' . | xargs sed -i 's/REPLACE_ME_EXCLUDE_MESSAGES_IN_CONVERSATIONS_API/{{ exclude_messages_in_conversations_api }}/g'; echo
    - runas: {{ user }}
    - cwd: {{ sfe_dir }}

symphony_fix_sfe_xpod_search:
  cmd.run:
    - name: grep -rl 'REPLACE_ME_X_POD_SEARCH' . | xargs sed -i 's/REPLACE_ME_X_POD_SEARCH/{{ xpod_search }}/g'; echo
    - runas: {{ user }}
    - cwd: {{ sfe_dir }}

symphony_fix_sfe_enable_analytics:
  cmd.run:
    - name: grep -rl 'REPLACE_ME_ENABLE_ANALYTICS' . | xargs sed -i 's/REPLACE_ME_ENABLE_ANALYTICS/{{ enable_analytics }}/g'; echo
    - runas: {{ user }}
    - cwd: {{ sfe_dir }}

symphony_fix_sfe_enable_optimal_performance:
  cmd.run:
    - name: grep -rl 'REPLACE_ME_ENABLE_OPTIMAL_PERFORMANCE' . | xargs sed -i 's/REPLACE_ME_ENABLE_OPTIMAL_PERFORMANCE/{{ enable_optimal_performance }}/g'; echo
    - runas: {{ user }}
    - cwd: {{ sfe_dir }}

symphony_fix_sfe_enable_encrypted_media_field:
  cmd.run:
    - name: grep -rl 'REPLACE_ME_ENABLE_ENCRYPTED_MEDIA_FIELD' . | xargs sed -i 's/REPLACE_ME_ENABLE_ENCRYPTED_MEDIA_FIELD/{{ enable_encrypted_media }}/g'; echo
    - runas: {{ user }}
    - cwd: {{ sfe_dir }}

symphony_fix_sfe_show_ib:
  cmd.run:
    - name: grep -rl 'REPLACE_ME_SHOW_IB' . | xargs sed -i 's/REPLACE_ME_SHOW_IB/{{ show_ib }}/g'; echo
    - runas: {{ user }}
    - cwd: {{ sfe_dir }}

symphony_fix_sfe_enable_read_only_chat:
  cmd.run:
    - name: grep -rl 'REPLACE_ME_ENABLE_READ_ONLY_CHAT' . | xargs sed -i 's/REPLACE_ME_ENABLE_READ_ONLY_CHAT/{{ enable_read_only_chat }}/g'; echo
    - runas: {{ user }}
    - cwd: {{ sfe_dir }}

symphony_fix_sfe_show_monitoring:
  cmd.run:
    - name: grep -rl 'REPLACE_ME_SHOW_MONITORING' . | xargs sed -i 's/REPLACE_ME_SHOW_MONITORING/{{ show_monitoring }}/g'; echo
    - runas: {{ user }}
    - cwd: {{ sfe_dir }}

symphony_fix_sfe_enable_blast:
  cmd.run:
    - name: grep -rl 'REPLACE_ME_ENABLE_BLAST_MODULE' . | xargs sed -i 's/REPLACE_ME_ENABLE_BLAST_MODULE/{{ enable_blast }}/g'; echo
    - runas: {{ user }}
    - cwd: {{ sfe_dir }}

symphony_fix_sfe_enable_inline_image:
  cmd.run:
    - name: grep -rl 'REPLACE_ME_DISABLE_INLINE_IMAGES' . | xargs sed -i 's/REPLACE_ME_DISABLE_INLINE_IMAGES/{{ disable_inline_image }}/g'; echo
    - runas: {{ user }}
    - cwd: {{ sfe_dir }}

disable_keyword_typeahead_ui:
  cmd.run:
    - name: grep -rl 'REPLACE_ME_DISABLE_KEYWORD_TYPEAHEAD_UI' . | xargs sed -i 's/REPLACE_ME_DISABLE_KEYWORD_TYPEAHEAD_UI/{{ disable_keyword_typeahead_ui }}/g'; echo
    - runas: {{ user }}
    - cwd: {{ sfe_dir }}

enable_enhanced_theme:
  cmd.run:
    - name: grep -rl 'REPLACE_ME_ENABLE_ENHANCED_THEME' . | xargs sed -i 's/REPLACE_ME_ENABLE_ENHANCED_THEME/{{ enable_enhanced_theme }}/g'; echo
    - runas: {{ user }}
    - cwd: {{ sfe_dir }}

enable_client_side_cache:
  cmd.run:
    - name: grep -rl 'REPLACE_ME_ENABLE_CACHE' . | xargs sed -i 's/REPLACE_ME_ENABLE_CACHE/{{ enable_client_side_cache }}/g'; echo
    - runas: {{ user }}
    - cwd: {{ sfe_dir }}

symphony_enable_chrome_redux_devtools:
  cmd.run:
    - name: grep -rl 'REPLACE_ME_ENABLE_CHROME_REDUX_DEVTOOLS' . | xargs sed -i 's/REPLACE_ME_ENABLE_CHROME_REDUX_DEVTOOLS/{{ enable_chrome_redux_devtools }}/g'; echo
    - runas: {{ user }}
    - cwd: {{ sfe_dir }}

{% endif %}
