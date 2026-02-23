{% from 'common/env_vars.sls' import old_pod,pod_id,pod_eid,pod_region,pod_defaults,pod_config,
                                     env,pod_name,short_region,client_short,client_group,
                                     hostname,domain,user,group,cloud_provider,
                                     allinone,allinone_ha,hostname_prefix,email_cloud_provider,
                                     public_pod, message_bus_provider, message_bus_use_encryption,
                                     message_bus_encryption_key, message_bus_impl_class, message_bus_namespace,
                                     xpod_snssqs_region, xpod_snssqs_encryption_key,xpod_ext_netty_pubsub_thread_count,
                                     xpod_snssqs_visibility_timeout, xpod_snssqs_visibility_timeout_on_error,
                                     xpod_message_bus_provider, xpod_message_bus_impl_class,
                                     pubsub_project_id, pubsub_application_name,
                                     pubsub_private_key_id, pubsub_private_key, pubsub_client_email,
                                     pubsub_token_uri, pubsub_timeout_consumer, pubsub_timeout_producer,
                                     pubsub_timeout_healthcheck, pubsub_dead_letter_queue_threshold, pubsub_ack_deadline,
                                     pubsub_error_ack_deadline,zk_quorum2, snssqs_message_bucket_name, snssqs_receive_message_wait_time,
                                     snssqs_message_retention_period, snssqs_visibility_timeout, snssqs_visibility_timeout_on_error,
                                     snssqs_max_number_of_messages, snssqs_dead_letter_queue_threshold,
                                     snssqs_aws_access_key_id, snssqs_aws_secret_key, snssqs_region,
                                     dlp_symproxy_timeout, dlp_symproxy_1mb_timeout, dlp_symproxy_5mb_timeout,
                                     dlp_symproxy_more_than_5mb_timeout, max_room_size,
                                     dlp_cache_duration_efpolicy, dlp_cache_duration_efwhitelist, dlp_cache_duration_efconfig,
                                     malware_scan_config_cache_duration, tenant_id, forwarder_url, storage_key, audit_publish_on_topic, audit2_namespace,
                                     audit2_message_bus_use_encryption, audit2_region  %}


{% from 'zk/vers.sls' import vers_major, vers_minor, vers_patch %}
{% from 'elk/env_vars.sls' import elk_url  %}
{% from 'mongodb_atlas/config.sls' import mongodb_atlas_active, mongodb_atlas_hosts,
                                          mongodb_atlas_replica_set, mongodb_atlas_username,
                                          mongodb_atlas_password, mongodb_atlas_auth_type %}

{% set dcm_dir = '/data/dcm' %}
{% set wenger_dir = '/data/utils' %}
{% set zk_config_file = dcm_dir + '/' + pod_name + '.json' %}
{% set zk_recipe_file = wenger_dir + '/recipes/zk-salt-recipe2.jinja' %}
{% set zk_recipe_file_with_context = wenger_dir + '/recipes/zk-salt-recipe-w-ctx.jinja' %}
{% set context_header_file = wenger_dir + '/recipes/context-header.jinja' %}

{# domain override for kubernetes -- kubernetes services do not permit use of the period character #}
{# ...but period characters were hardcoded all over this file before kubernetes existed #}
{% if saltenv != 'kubernetes' %}
  {% set domain = '.' + domain %}
{% endif %}
{# domain override for kubernetes -- section end #}

{# get JWK private decoded as is from base64 #}
{% set idm_jwk_priv = salt['hashutil.base64_b64decode'](salt['pillar.get'](pod_defaults + ':idm:envJwtSigningKey:content' )) %}
{# get JWKS  decoded as is from base64 #}
{% set idm_jwks = salt['hashutil.base64_b64decode'](salt['pillar.get'](pod_defaults + ':idm:envJwtPublicKeySet:content', '' )) %}

{% set idm_jwt_expiration_interval = salt['pillar.get']('idm:envJwtExpirationInterval') %}

{% set idm_jwt_scopes = salt['pillar.get']('idm:envJwtScopes', {}) %}
{% for scope in idm_jwt_scopes %}
{% do idm_jwt_scopes.update({scope : idm_jwt_scopes[scope]|join(' ')}) %}
{% endfor %}

{% set idm_jwt_role_scopes = salt['pillar.get']('idm:envJwtRoleScopes', {}) %}
{% for scope in idm_jwt_role_scopes %}
{% do idm_jwt_role_scopes.update({scope : idm_jwt_role_scopes[scope]|join(' ')}) %}
{% endfor %}

{# get common values #}
{% set ftp_admin = salt['pillar.get'](pod_defaults + ':retention:ftp_admin') %}
{% set ftp_admin_pw = salt['pillar.get'](pod_defaults + ':retention:ftp_admin_pw') %}
{% set ftp_user = salt['pillar.get'](pod_defaults + ':retention:ftp_user') %}
{% set ftp_user_pw = salt['pillar.get'](pod_defaults + ':retention:ftp_user_pw') %}
{% set ftp_creme_user = salt['pillar.get'](pod_defaults + ':retention:ftp_creme_user') %}
{% set ftp_creme_user_pw = salt['pillar.get'](pod_defaults + ':retention:ftp_creme_user_pw') %}

{% set uploader_access_key =
          salt['pillar.get'](pod_config + ':access_keys:' + pod_name + '-file-upload' + ':access_key') %}
{% if not uploader_access_key %}
{% set uploader_access_key =
          salt['pillar.get'](pod_config + ':access_keys:' + client_short + '-file-upload' + ':access_key') %}
{% endif %}

{% set uploader_secret_key =
          salt['pillar.get'](pod_config + ':access_keys:' + pod_name + '-file-upload' + ':secret_access_key') %}
{% if not uploader_secret_key %}
{% set uploader_secret_key =
          salt['pillar.get'](pod_config + ':access_keys:' + client_short + '-file-upload' + ':secret_access_key') %}
{% endif %}

{# GCE Cloud Storage credentials #}
{% set gce_project_id = salt['pillar.get'](pod_config + ':gce_project', '') %}
{% set gce_storage_account_name = salt['pillar.get'](pod_config + ':gce_access_keys:' + pod_name + '-file-upload' + ':client_email', '') %}
{% set gce_storage_account_private_key = salt['pillar.get'](pod_config + ':gce_access_keys:' + pod_name + '-file-upload' + ':private_key', '') %}
{# Escape the "\n" special characters in the private key. #}
{% set gce_storage_account_private_key = gce_storage_account_private_key.replace("\\n", "\\\\n") %}

{# GCE Hazelcast credentials #}
{% set gce_hazelcast_account_name = salt['pillar.get'](pod_config + ':gce_access_keys:' + pod_name + '-hazelcast' + ':client_email', '') %}
{% set gce_hazelcast_account_private_key = salt['pillar.get'](pod_config + ':gce_access_keys:' + pod_name + '-hazelcast' + ':private_key', '') %}
{# Escape the "\n" special characters in the private key. #}
{% set gce_hazelcast_account_private_key = gce_hazelcast_account_private_key.replace("\\n", "\\\\n") %}

{# Hazelcast License Key #}
{% set hazelcast_license_key = salt['pillar.get'](pod_defaults + ':hazelcast_license_key', '') %}
{% set hazelcast_license_key = salt['pillar.get'](pod_config  + ':hazelcast_license_key', hazelcast_license_key) %}
{% set hazelcast_license_key = salt['grains.get']('hazelcast_license_key', hazelcast_license_key) %}

{# CGE Content Export credentials #}
{% set gce_cecl_storage_account_name = salt['pillar.get'](pod_config + ':gce_access_keys:' + pod_name + '-chat-ce' + ':client_email', '') %}
{% set gce_cecl_storage_private_key = salt['pillar.get'](pod_config + ':gce_access_keys:' + pod_name + '-chat-ce' + ':private_key', '') %}
{% set gce_cecl_storage_private_key = gce_cecl_storage_private_key.replace("\\n", "\\\\n") %}

{# AWS Content Export credentials #}
{% set aws_cecl_storage_access_key = salt['pillar.get'](pod_config + ':access_keys:' + pod_name + '-chat-ce' + ':access_key', '') %}
{% set aws_cecl_storage_secret_key = salt['pillar.get'](pod_config + ':access_keys:' + pod_name + '-chat-ce' + ':secret_access_key', '') %}

{# Email configuration. Sendgrid API key. #}
{% set sendgrid_api_key = salt['pillar.get'](pod_defaults + ':sendgrid:api_key', '') %}
{% set sendgrid_api_key = salt['pillar.get'](pod_config + ':sendgrid:api_key', sendgrid_api_key) %}

{% set hostname_format = salt['pillar.get'](pod_config + ':hostname_format', 'orig') %}
{% set retention_format = salt['pillar.get'](pod_config + ':retention_format', '') %}

{% set hsm_keystore = salt['pillar.get'](pod_config + ':hsm') %}
{% if hsm_keystore is not defined or hsm_keystore == '' %}
{% set hsm_keystore = salt['pillar.get'](pod_defaults + ':default_hsm', pod_name + '-hsm.jck') %}
{% endif %}

{% set hsm_keystore_pw = salt['pillar.get'](pod_config + ':hsm_pw') %}
{% if hsm_keystore_pw is not defined or hsm_keystore_pw == '' %}
{% set hsm_keystore_pw = salt['pillar.get'](pod_defaults + ':default_hsm_pw') %}
{% endif %}

{% set hsm_partition_name = salt['pillar.get'](pod_config + ':hsm_partition_name') %}
{% if hsm_partition_name is not defined or hsm_partition_name == '' %}
{% set hsm_partition_name = salt['pillar.get'](pod_defaults + ':hsm_partition_name','na') %}
{% endif %}

{% set hsm_partition_pw = salt['pillar.get'](pod_config + ':hsm_partition_pw') %}
{% if hsm_partition_pw is not defined or hsm_partition_pw == '' %}
{% set hsm_partition_pw = salt['pillar.get'](pod_defaults + ':hsm_partition_pw','na') %}
{% endif %}

{% set keymanager_pw = salt['pillar.get'](pod_config + ':keymanager_pw') %}
{% if keymanager_pw is not defined or keymanager_pw == '' %}
{% set keymanager_pw = salt['pillar.get'](pod_defaults + ':default_keymanager_pw') %}
{% endif %}

{% set relay_entity_key = salt['pillar.get'](pod_config + ':relay_entity_key') %}
{% if relay_entity_key is not defined or relay_entity_key == '' %}
{% set relay_entity_key = salt['pillar.get'](pod_defaults + ':default_relay_entity_key') %}
{% endif %}

{% set jwt_pem_public = salt['pillar.get'](pod_config + ':jwt_pem_public') %}
{% if jwt_pem_public is not defined or jwt_pem_public == '' %}
{% set jwt_pem_public = salt['pillar.get'](pod_defaults + ':jwt_pem_public') %}
{% endif %}

{% set jwt_pem_private = salt['pillar.get'](pod_config + ':jwt_pem_private') %}
{% if jwt_pem_private is not defined or jwt_pem_private == '' %}
{% set jwt_pem_private = salt['pillar.get'](pod_defaults + ':jwt_pem_private') %}
{% endif %}

{% set apigateway_token_secret = salt['pillar.get'](pod_config + ':apigateway_token_secret') %}
{% if apigateway_token_secret is not defined or apigateway_token_secret == '' %}
{% set apigateway_token_secret = salt['pillar.get'](pod_defaults + ':apigateway_token_secret') %}
{% endif %}

{% set ib_store_type = salt['pillar.get'](pod_config + ':ib_store_type') %}
{% if ib_store_type is not defined or ib_store_type == '' %}
{% set ib_store_type = salt['pillar.get'](pod_defaults + ':ib_store_type', 'SINGLE') %}
{% endif %}

{% set twilio_account_sid = salt['pillar.get'](pod_config + ':twilio_account_sid') %}
{% if twilio_account_sid is not defined or twilio_account_sid == '' %}
{% set twilio_account_sid = salt['pillar.get'](pod_defaults + ':twilio_account_sid') %}
{% endif %}

{% set twilio_auth_token = salt['pillar.get'](pod_config + ':twilio_auth_token') %}
{% if twilio_auth_token is not defined or twilio_auth_token == '' %}
{% set twilio_auth_token = salt['pillar.get'](pod_defaults + ':twilio_auth_token') %}
{% endif %}

{% set twilio_number = salt['pillar.get'](pod_config + ':twilio_number') %}
{% if twilio_number is not defined or twilio_number == '' %}
{% set twilio_number = salt['pillar.get'](pod_defaults + ':twilio_number') %}
{% endif %}

{% set twilio_messaging_sid = salt['pillar.get'](pod_config + ':twilio_messaging_sid') %}
{% if twilio_messaging_sid is not defined or twilio_messaging_sid == '' %}
{% set twilio_messaging_sid = salt['pillar.get'](pod_defaults + ':twilio_messaging_sid') %}
{% endif %}

{% set marketo_client_id = salt['pillar.get'](pod_config + ':marketo_client_id') %}
{% if marketo_client_id is not defined or marketo_client_id == '' %}
{% set marketo_client_id = salt['pillar.get'](pod_defaults + ':marketo_client_id') %}
{% endif %}

{% set marketo_client_secret = salt['pillar.get'](pod_config + ':marketo_client_secret') %}
{% if marketo_client_secret is not defined or marketo_client_secret == '' %}
{% set marketo_client_secret = salt['pillar.get'](pod_defaults + ':marketo_client_secret') %}
{% endif %}

{% set marketo_client_uri = salt['pillar.get'](pod_config + ':marketo_client_uri') %}
{% if marketo_client_uri is not defined or marketo_client_uri == '' %}
{% set marketo_client_uri = salt['pillar.get'](pod_defaults + ':marketo_client_uri') %}
{% endif %}

{% set file_sharing_disclaimer  = salt['pillar.get'](pod_config + ':file_sharing_disclaimer') %}
{% if file_sharing_disclaimer is not defined or file_sharing_disclaimer == '' %}
{% set file_sharing_disclaimer  = salt['pillar.get'](pod_defaults + ':file_sharing_disclaimer', False) %}
{% endif %}

{% set enforce_csrf_validation = salt['pillar.get'](pod_defaults + ':enforce_csrf_validation', True) %}
{% set enforce_csrf_validation = salt['pillar.get'](pod_config + ':enforce_csrf_validation', enforce_csrf_validation) %}

{% set mongo_dbReadPreference = salt['pillar.get'](pod_defaults + ':mongo_dbReadPreference', 'nearest') %}
{% set mongo_dbReadPreference = salt['pillar.get'](pod_config + ':mongo_dbReadPreference', mongo_dbReadPreference) %}

{% set mongo_dbWritePreference = salt['pillar.get'](pod_defaults + ':mongo_dbWritePreference', 'majority') %}
{% set mongo_dbWritePreference = salt['pillar.get'](pod_config + ':mongo_dbWritePreference', mongo_dbWritePreference) %}

{% set dataquery_rateLimit = salt['pillar.get'](pod_defaults + ':dataquery_rateLimit', '200') %}
{% set dataquery_rateLimit = salt['pillar.get'](pod_config + ':dataquery_rateLimit', dataquery_rateLimit) %}

{% set dataquery_retry_seconds = salt['pillar.get'](pod_defaults + ':dataquery_retry_seconds', '5') %}
{% set dataquery_retry_seconds = salt['pillar.get'](pod_config + ':dataquery_retry_seconds', dataquery_retry_seconds) %}

{% set dataquery_scale_down_latency = salt['pillar.get'](pod_defaults + ':sbe_endpoint_throttling:dataquery:scale_down_latency', '1000') %}
{% set dataquery_scale_down_latency = salt['pillar.get'](pod_config + ':sbe_endpoint_throttling:dataquery:scale_down_latency', dataquery_scale_down_latency) %}

{% set dataquery_min_permits = salt['pillar.get'](pod_defaults + ':sbe_endpoint_throttling:dataquery:min_permits', '3') %}
{% set dataquery_min_permits = salt['pillar.get'](pod_config + ':sbe_endpoint_throttling:dataquery:min_permits', dataquery_min_permits) %}

{% set dataquery_max_permits = salt['pillar.get'](pod_defaults + ':sbe_endpoint_throttling:dataquery:max_permits', '100') %}
{% set dataquery_max_permits = salt['pillar.get'](pod_config + ':sbe_endpoint_throttling:dataquery:max_permits', dataquery_max_permits) %}

{% set threadquery_scale_down_latency = salt['pillar.get'](pod_defaults + ':sbe_endpoint_throttling:threadquery:scale_down_latency', '1000') %}
{% set threadquery_scale_down_latency = salt['pillar.get'](pod_config + ':sbe_endpoint_throttling:threadquery:scale_down_latency', threadquery_scale_down_latency) %}

{% set threadquery_min_permits = salt['pillar.get'](pod_defaults + ':sbe_endpoint_throttling:threadquery:min_permits', '3') %}
{% set threadquery_min_permits = salt['pillar.get'](pod_config + ':sbe_endpoint_throttling:threadquery:min_permits', threadquery_min_permits) %}

{% set threadquery_max_permits = salt['pillar.get'](pod_defaults + ':sbe_endpoint_throttling:threadquery:max_permits', '100') %}
{% set threadquery_max_permits = salt['pillar.get'](pod_config + ':sbe_endpoint_throttling:threadquery:max_permits', threadquery_max_permits) %}

{% set filterquery_scale_down_latency = salt['pillar.get'](pod_defaults + ':sbe_endpoint_throttling:filterquery:scale_down_latency', '1000') %}
{% set filterquery_scale_down_latency = salt['pillar.get'](pod_config + ':sbe_endpoint_throttling:filterquery:scale_down_latency', filterquery_scale_down_latency) %}

{% set filterquery_min_permits = salt['pillar.get'](pod_defaults + ':sbe_endpoint_throttling:filterquery:min_permits', '3') %}
{% set filterquery_min_permits = salt['pillar.get'](pod_config + ':sbe_endpoint_throttling:filterquery:min_permits', filterquery_min_permits) %}

{% set filterquery_max_permits = salt['pillar.get'](pod_defaults + ':sbe_endpoint_throttling:filterquery:max_permits', '100') %}
{% set filterquery_max_permits = salt['pillar.get'](pod_config + ':sbe_endpoint_throttling:filterquery:max_permits', filterquery_max_permits) %}

{% set account_scale_down_latency = salt['pillar.get'](pod_defaults + ':sbe_endpoint_throttling:account:scale_down_latency', '1000') %}
{% set account_scale_down_latency = salt['pillar.get'](pod_config + ':sbe_endpoint_throttling:account:scale_down_latency', account_scale_down_latency) %}

{% set account_min_permits = salt['pillar.get'](pod_defaults + ':sbe_endpoint_throttling:account:min_permits', '3') %}
{% set account_min_permits = salt['pillar.get'](pod_config + ':sbe_endpoint_throttling:account:min_permits', account_min_permits) %}

{% set account_max_permits = salt['pillar.get'](pod_defaults + ':sbe_endpoint_throttling:account:max_permits', '100') %}
{% set account_max_permits = salt['pillar.get'](pod_config + ':sbe_endpoint_throttling:account:max_permits', account_max_permits) %}

{% set deactivated_conversations_low_priority_retry_after_seconds = salt['pillar.get'](pod_defaults + ':sbe_endpoint_throttling:deactivated_conversations:low_priority_retry_after_seconds', '60') %}
{% set deactivated_conversations_low_priority_retry_after_seconds = salt['pillar.get'](pod_config + ':sbe_endpoint_throttling:deactivated_conversations:low_priority_retry_after_seconds', deactivated_conversations_low_priority_retry_after_seconds) %}

{% set deactivated_conversations_high_priority_retry_after_seconds = salt['pillar.get'](pod_defaults + ':sbe_endpoint_throttling:deactivated_conversations:high_priority_retry_after_seconds', '10') %}
{% set deactivated_conversations_high_priority_retry_after_seconds = salt['pillar.get'](pod_config + ':sbe_endpoint_throttling:deactivated_conversations:high_priority_retry_after_seconds', deactivated_conversations_high_priority_retry_after_seconds) %}

{% set deactivated_conversations_scale_down_latency = salt['pillar.get'](pod_defaults + ':sbe_endpoint_throttling:deactivated_conversations:scale_down_latency', '1000') %}
{% set deactivated_conversations_scale_down_latency = salt['pillar.get'](pod_config + ':sbe_endpoint_throttling:deactivated_conversations:scale_down_latency', deactivated_conversations_scale_down_latency) %}

{% set deactivated_conversations_min_permits = salt['pillar.get'](pod_defaults + ':sbe_endpoint_throttling:deactivated_conversations:min_permits', '3') %}
{% set deactivated_conversations_min_permits = salt['pillar.get'](pod_config + ':sbe_endpoint_throttling:deactivated_conversations:min_permits', deactivated_conversations_min_permits) %}

{% set deactivated_conversations_max_permits = salt['pillar.get'](pod_defaults + ':sbe_endpoint_throttling:deactivated_conversations:max_permits', '100') %}
{% set deactivated_conversations_max_permits = salt['pillar.get'](pod_config + ':sbe_endpoint_throttling:deactivated_conversations:max_permits', deactivated_conversations_max_permits) %}

{% set enforce_post_message_length_check = salt['pillar.get'](pod_defaults + ':enforce_post_message_length_check', False) %}
{% set enforce_post_message_length_check = salt['pillar.get'](pod_config   + ':enforce_post_message_length_check', enforce_post_message_length_check) %}

{# Settings for Elasticsearch (to be used in place of Solr) #}
{# Local Directory Search #}
{% set elasticsearch_people_enabled = salt['pillar.get'](pod_defaults + ':elasticsearch_people_enabled', False) %}
{% set elasticsearch_people_enabled = salt['pillar.get'](pod_config + ':elasticsearch_people_enabled', elasticsearch_people_enabled) %}
{% set elasticsearch_people_hostname = salt['pillar.get'](pod_defaults + ':elasticsearch_people_hostname', '127.0.0.1') %}
{% set elasticsearch_people_hostname = salt['pillar.get'](pod_config + ':elasticsearch_people_hostname', elasticsearch_people_hostname) %}
{% set elasticsearch_people_port = salt['pillar.get'](pod_defaults + ':elasticsearch_people_port', '9201') %}
{% set elasticsearch_people_port = salt['pillar.get'](pod_config + ':elasticsearch_people_port', elasticsearch_people_port) %}
{% set elasticsearch_people_namespace = salt['pillar.get'](pod_defaults + ':elasticsearch_people_namespace', pod_name) %}
{% set elasticsearch_people_namespace = salt['pillar.get'](pod_config + ':elasticsearch_people_namespace', elasticsearch_people_namespace) %}

{# Room Search #}
{% set elasticsearch_room_enabled = salt['pillar.get'](pod_defaults + ':elasticsearch_room_enabled', False) %}
{% set elasticsearch_room_enabled = salt['pillar.get'](pod_config + ':elasticsearch_room_enabled', elasticsearch_room_enabled) %}
{% set elasticsearch_room_hostname = salt['pillar.get'](pod_defaults + ':elasticsearch_room_hostname', '127.0.0.1') %}
{% set elasticsearch_room_hostname = salt['pillar.get'](pod_config + ':elasticsearch_room_hostname', elasticsearch_room_hostname) %}
{% set elasticsearch_room_port = salt['pillar.get'](pod_defaults + ':elasticsearch_room_port', '9201') %}
{% set elasticsearch_room_port = salt['pillar.get'](pod_config + ':elasticsearch_room_port', elasticsearch_room_port) %}
{% set elasticsearch_room_namespace = salt['pillar.get'](pod_defaults + ':elasticsearch_room_namespace', pod_name) %}
{% set elasticsearch_room_namespace = salt['pillar.get'](pod_config + ':elasticsearch_room_namespace', elasticsearch_room_namespace) %}

{# Social Message Search #}
{% set elasticsearch_social_message_enabled = salt['pillar.get'](pod_defaults + ':elasticsearch_social_message_enabled', False) %}
{% set elasticsearch_social_message_enabled = salt['pillar.get'](pod_config + ':elasticsearch_social_message_enabled', elasticsearch_social_message_enabled) %}
{% set elasticsearch_social_message_hostname = salt['pillar.get'](pod_defaults + ':elasticsearch_social_message_hostname', '127.0.0.1') %}
{% set elasticsearch_social_message_hostname = salt['pillar.get'](pod_config + ':elasticsearch_social_message_hostname', elasticsearch_social_message_hostname) %}
{% set elasticsearch_social_message_port = salt['pillar.get'](pod_defaults + ':elasticsearch_social_message_port', '9201') %}
{% set elasticsearch_social_message_port = salt['pillar.get'](pod_config + ':elasticsearch_social_message_port', elasticsearch_social_message_port) %}
{% set elasticsearch_social_message_namespace = salt['pillar.get'](pod_defaults + ':elasticsearch_social_message_namespace', pod_name) %}
{% set elasticsearch_social_message_namespace = salt['pillar.get'](pod_config + ':elasticsearch_social_message_namespace', elasticsearch_social_message_namespace) %}

{# can_show_history #}
{# Strategy: pod_defaults, salt override for public, pillar settings #}
{% set can_show_history = salt['pillar.get'](pod_defaults + ':can_show_history', False) %}
{% if public_pod == True %}
{%  set can_show_history = True %}
{% endif %}
{% set can_show_history = salt['pillar.get'](pod_config   + ':can_show_history', can_show_history) %}

{% set cep = salt['pillar.get'](pod_defaults + ':cep', False) %}
{% set cep = salt['pillar.get'](pod_config   + ':cep', cep) %}

{% set cep_sponsor_pod_id = salt['pillar.get'](pod_defaults + ':cep_sponsor_pod_id', '') %}
{% set cep_sponsor_pod_id = salt['pillar.get'](pod_config   + ':cep_sponsor_pod_id', cep_sponsor_pod_id) %}

{% set my_cep_podIds = salt['pillar.get'](pod_defaults + ':my_cep_podIds', '') %}
{% set my_cep_podIds = salt['pillar.get'](pod_config   + ':my_cep_podIds', my_cep_podIds) %}

{% set km_issuing_ca = salt['pillar.get'](pod_defaults + ':km_issuing_ca', False) %}
{% set km_issuing_ca = salt['pillar.get'](pod_config   + ':km_issuing_ca', km_issuing_ca) %}

{% set keep_old_domain = salt['pillar.get'](pod_defaults + ':keep_old_domain', False) %}
{% set keep_old_domain = salt['pillar.get'](pod_config   + ':keep_old_domain', keep_old_domain) %}

{% set avatars_access_key  = salt['pillar.get'](pod_defaults + ':avatars_access_key', '') %}
{% set avatars_secret_key  = salt['pillar.get'](pod_defaults + ':avatars_secret_key', '') %}
{% set avatars_folder_name  = salt['pillar.get'](pod_defaults + ':avatars_folder_name', pod_name) %}
{% set avatars_folder_name  = salt['pillar.get'](pod_config + ':avatars_folder_name', avatars_folder_name) %}

{% set dir_client_read_timeout = salt['pillar.get'](pod_config + ':dir_client_read_timeout') %}
{% if dir_client_read_timeout is not defined or dir_client_read_timeout == '' %}
{% set dir_client_read_timeout = salt['pillar.get'](pod_defaults + ':dir_client_read_timeout', '3000') %}
{% endif %}

{% set dir_client_connections_total = salt['pillar.get'](pod_config + ':dir_client_connections_total') %}
{% if dir_client_connections_total is not defined or dir_client_connections_total == '' %}
{% set dir_client_connections_total = salt['pillar.get'](pod_defaults + ':dir_client_connections_total', '300') %}
{% endif %}

{% set dir_client_connections_per_route = salt['pillar.get'](pod_config + ':dir_client_connections_per_route') %}
{% if dir_client_connections_per_route is not defined or dir_client_connections_per_route == '' %}
{% set dir_client_connections_per_route = salt['pillar.get'](pod_defaults + ':dir_client_connections_per_route', '150') %}
{% endif %}

{% set user_connections_pending_outgoing_limit = salt['pillar.get'](pod_config + ':user_connections_pending_outgoing_limit') %}
{% if user_connections_pending_outgoing_limit is not defined or user_connections_pending_outgoing_limit == '-1' %}
{% set user_connections_pending_outgoing_limit = salt['pillar.get'](pod_defaults + ':user_connections_pending_outgoing_limit', '-1') %}
{% endif %}

{# set s3 bucket names #}
{% set zk_s3_legacy_bucket = salt['pillar.get'](pod_config + ':legacy_s3_bucket') %}
{% if zk_s3_legacy_bucket is defined and not zk_s3_legacy_bucket == '' %}
{% set bucket_avatars = zk_s3_legacy_bucket + '-avatars-v1' %}
{% set bucket_presence = zk_s3_legacy_bucket + '-infinispan-presence-v1' %}
{% set bucket_uploads = zk_s3_legacy_bucket + '-uploads-v1' %}
{% set bucket_cecl = zk_s3_legacy_bucket + '-chat-ce' %}
{% else %}
{% set bucket_avatars = pod_name + '-avatars-v1' %}
{% set bucket_presence = pod_name + '-infinispan-presence-v1' %}
{% set bucket_uploads = pod_name + '-uploads-v1' %}
{% set bucket_cecl = pod_name + '-chat-ce' %}
{% endif %}

{% set global_avatar_bucket =  salt['pillar.get'](pod_defaults + ':global_avatar_bucket', 'dev-global-avatars') %}

{% set global_file_access_key  = salt['pillar.get'](pod_defaults + ':global_file_access_key', '') %}
{% set global_file_secret_key  = salt['pillar.get'](pod_defaults + ':global_file_secret_key', '') %}
{% set global_file_bucket =  salt['pillar.get'](pod_defaults + ':global_file_bucket', 'dev-global-file-uploads') %}

{# override some things for prod pod #}
{% if old_pod == 'prod' %}
{% set bucket_uploads = 'production-uploads-v1' %}
{% endif %}

{# override some things for qa pod #}
{% if old_pod == 'qa' %}
{% set bucket_installer = 'qa-resources.symphony.com' %}
{% else %}
{% set bucket_installer = 'resources.symphony.com' %}
{% endif %}

{% if env == 'qa' or env == 'dev' %}
{% set from_email = 'no-reply-' + env + '@symphony.com' %}
{% set from_email_internal = 'no-reply-' + env + '@symphony.com' %}
{% else %}
{% set from_email = 'no-reply@symphony.com' %}
{% set from_email_internal = 'no-reply@symphony.com' %}
{% endif %}

{# Email configuration. Sendgrid from_email & from_email_internal configuration #}
{% if email_cloud_provider == 'sendgrid' %}
  {% set from_email = salt['pillar.get'](pod_defaults + ':sendgrid:from_email', 'no-reply@notifications.symphony.com') %}
  {% set from_email = salt['pillar.get'](pod_config + ':sendgrid:from_email', from_email) %}
  {% set from_email_internal = salt['pillar.get'](pod_defaults + ':sendgrid:from_email_internal', 'no-reply@notifications.symphony.com') %}
  {% set from_email_internal = salt['pillar.get'](pod_config + ':sendgrid:from_email_internal', from_email_internal) %}
{% endif %}

{% set mon_graphite_uri = salt['pillar.get'](pod_config + ':mon_graphite_uri') %}
{% if mon_graphite_uri is not defined or mon_graphite_uri == '' %}
{% set mon_graphite_uri = salt['pillar.get'](pod_defaults + ':mon_graphite_uri') %}
{% endif %}
{% if mon_graphite_uri is not defined or mon_graphite_uri == '' %}
{% set mon_graphite_uri = hostname_prefix + '-' + 'mon1' + domain %}
{% endif %}

{% set mon_statsd_uri = salt['pillar.get'](pod_config + ':mon_statsd_uri') %}
{% if mon_statsd_uri is not defined or mon_statsd_uri == '' %}
{% set mon_statsd_uri = salt['pillar.get'](pod_defaults + ':mon_statsd_uri') %}
{% endif %}
{% if mon_statsd_uri is not defined or mon_statsd_uri == '' %}
{% set mon_statsd_uri = hostname_prefix + '-' + 'mon1' + domain %}
{% endif %}

{% set mon_graphite_port = '2003' %}
{% set mon_statsd_port = '3000' %}

{% set app_metrics = salt['pillar.get'](pod_config + ':app_metrics') %}
{% if app_metrics is not defined or app_metrics == '' %}
{% set app_metrics = salt['pillar.get'](pod_defaults + ':app_metrics', '0') %}
{% endif %}

{% set admin_users = salt['pillar.get'](pod_config + ':admin_users','') %}

{% if dir_base_uri is not defined or dir_base_uri == '' %}
  {% set dir_base_uri = salt['grains.get']('dir_base_uri') %}
{% endif %}
{% if dir_base_uri is not defined or dir_base_uri == '' %}
  {% set dir_base_uri = salt['pillar.get'](pod_config + ':dir_base_uri') %}
{% endif %}
{% if dir_base_uri is not defined or dir_base_uri == '' %}
  {% set dir_base_uri = salt['pillar.get'](pod_defaults + ':dir_base_uri') %}
{% endif %}
{% if dir_base_uri is not defined or dir_base_uri == '' %}
  {% set dir_base_uri = 'https://please-define-me-in-salt-pillar.symphony.com' %}
{% endif %}

{% set pod_eid_original =  pod_eid %}
{% if saltenv == 'deathstar' %}
{% set pod_eid =  salt['grains.get']('pod_eid_override','') %}
{% endif %}
{% if pod_eid is not defined or pod_eid == '' %}
{% set pod_eid = pod_eid_original %}
{% endif %}

{% if env in ['deathstar','hyperdrive','kubernetes']  %}
{% set dir_api_key =  salt['grains.get']('dir_api_key', '') %}
{% endif %}
{% if dir_api_key is not defined or dir_api_key == '' %}
{% set dir_api_key = salt['pillar.get'](pod_config + ':dir_api_key') %}
{% endif %}
{% if dir_api_key is not defined or dir_api_key == '' %}
{% set dir_api_key = salt['pillar.get'](pod_defaults + ':dir_api_key') %}
{% endif %}
{% if dir_api_key is not defined or dir_api_key == '' %}
{% set dir_api_key = 'not-a-real-auth-ask-if-you-need-one' %}
{% endif %}

{# xpod_servers override for kubernetes -- section begin #}
{# in kubernetes, xpod servers are behind a service and there is no need to deal with individual hosts here #}
{% if saltenv != 'kubernetes' %}
  {% set xpod_port = '8992' %}
  {% set xpod_servers = hostname + domain %}
  {% set xpod_servers_list = salt['grains.get']('xpod_servers', '') %}
  {% if xpod_servers_list is not defined or xpod_servers_list == '' %}
  {% set xpod_servers_list = salt['pillar.get'](pod_config + ':xpod_servers') %}
  {% endif %}
  {% if xpod_servers_list is not defined or xpod_servers_list == '' %}
  {% set xpod_servers_list = salt['pillar.get'](pod_defaults + ':xpod_servers') %}
  {% endif %}

  {% if xpod_servers_list is defined and xpod_servers_list != '' %}
  {% set separator = domain + ',' %}
  {% set xpod_servers = xpod_servers_list|join(separator) + domain %}
  {% endif %}
{% endif %}
{# xpod_servers override for kubernetes -- section end #}


{% set content_export_user = client_short + '-contentexport' %}

{% set slave_presence = salt['pillar.get'](pod_config + ':slave_presence') %}
{% if slave_presence is not defined or slave_presence == '' %}
{% set slave_presence = salt['pillar.get'](pod_defaults + ':slave_presence', False) %}
{% endif %}

{% set vanity_name = salt['pillar.get'](pod_config + ':vanity_name') %}

{# get elb name from pillars and use vanity_name as default elb name #}
{% set elb_external = salt['pillar.get'](pod_config + ':elb_external', vanity_name) %}
{% set elb_internal = salt['pillar.get'](pod_config + ':elb_internal', vanity_name) %}

{# allow elb names to be overrideble from grains #}
{% set elb_external = salt['grains.get']('elb_external', elb_external) %}
{% set elb_internal = salt['grains.get']('elb_internal', elb_internal) %}

{% if keep_old_domain == False and (env == 'dev' or env == 'qa') %}
  {% set elb_external_full_host = elb_external + '.' + env + domain %}
  {% set elb_internal_full_host = elb_internal + '.' + env + domain %}
{% else -%}
  {% set elb_external_full_host = elb_external + domain %}
  {% set elb_internal_full_host = elb_internal + domain %}
{% endif -%}

{% set km_external = salt['grains.get']('km_external', elb_external) %}
{% if keep_old_domain == False and (env == 'dev' or env == 'qa') %}
  {% set km_external_full_host = km_external + '.' + env + domain %}
{% else -%}
  {% set km_external_full_host = km_external+ domain %}
{% endif -%}

{% set legacy_es_elb_clustername = salt['pillar.get'](pod_config + ':legacy_es_elb_clustername', False) %}
{% if legacy_es_elb_clustername == True %}
{% set clustername = elb_external %}
{% else %}
{% set clustername = pod_name %}
{% endif %}

{% if allinone_ha %} #{
  {% set zk_quorum = zk_quorum2 %}
  {% set zk_quorum_hbase = zk_quorum2 %}
  {% set zk_quorum_kafka = zk_quorum2 %}
  {% set solr_index_url = zk_quorum2 + '/solr' %}
  {% set solr_query_url = zk_quorum2 + '/solr' %}

  {% set kafka_list = salt['grains.get']('kafkas', '') %}
  {% set kafka_separator = domain + ':9092,' %}
  {% if not kafka_list or kafka_list == '' %}
    {% set kafka_brokers = '' %}
  {% else %}
    {% set kafka_brokers = kafka_list|join(kafka_separator) + domain + ':9092' %}
  {% endif %}

  {% set mongo_list = salt['grains.get']('mongos', '') %}
  {% set mongo_separator = domain + ':27017,' %}
  {% set mongo_servers = mongo_list|join(mongo_separator) + domain + ':27017' %}

{% elif allinone %}
  {% set zk_quorum = zk_quorum2 %}
  {% set zk_quorum_hbase = zk_quorum2 %}
  {% set zk_quorum_kafka = zk_quorum2 %}
  {% set solr_index_url = zk_quorum2 + '/solr' %}
  {% set solr_query_url = zk_quorum2 + '/solr' %}

  {% set kafka_brokers = hostname + domain + ':9092' %}
  {% set mongo_servers = hostname + domain + ':27017' %}

{% else %}
  {% set zk1 = hostname_prefix + '-zookeeper1.symphony.com:2181' %}
  {% set zk2 = hostname_prefix + '-zookeeper2.symphony.com:2181' %}
  {% set zk3 = hostname_prefix + '-zookeeper3.symphony.com:2181' %}
  {% set zk_quorum = zk1 + ',' + zk2 + ',' + zk3 %}
  {% set zk_quorum_hbase = zk1 + ',' + zk2 + ',' + zk3 %}
  {% set zk_quorum_kafka = zk1 + ',' + zk2 + ',' + zk3 %}
  {% set solr_index_url = zk_quorum + '/solr' %}
  {% set solr_query_url = zk_quorum + '/solr' %}

  {% set kafka1 = hostname_prefix + '-kafka1.symphony.com:9092' %}
  {% set kafka2 = hostname_prefix + '-kafka2.symphony.com:9092' %}
  {% set kafka3 = hostname_prefix + '-kafka3.symphony.com:9092' %}
  {% set kafka_brokers = kafka1 + ',' + kafka2 + ',' + kafka3 %}

  {% set mongo1 = hostname_prefix + '-mongo1.symphony.com:27017' %}
  {% set mongo2 = hostname_prefix + '-mongo2.symphony.com:27017' %}
  {% set mongo3 = hostname_prefix + '-mongo3.symphony.com:27017' %}
  {% set mongo_servers = mongo1 + ',' + mongo2 + ',' + mongo3  %}
{% endif %} #}

{# Override MongoDB configurations if MongoDB Atlas is enabled -#}
{% set mongo_auth_type = 'none' %}
{% set mongo_auth_username = '' %}
{% set mongo_auth_password = '' %}
{% if mongodb_atlas_active == True %}
  {% set mongo_servers = mongodb_atlas_hosts %}
  {% set mongo_auth_type = mongodb_atlas_auth_type %}
  {% set mongo_auth_username = mongodb_atlas_username %}
  {% set mongo_auth_password = mongodb_atlas_password %}
{% endif %}

{# Multi-Tenant HBase will have it's own ZK, so allow override -#}
{% set zk_quorum_hbase = salt['pillar.get'](pod_defaults + ':hbase_zk_quorum', zk_quorum_hbase) %}
{% set zk_quorum_hbase = salt['pillar.get'](pod_config + ':hbase_zk_quorum', zk_quorum_hbase) %}

{% set hazelcast_file_name = 'hazelcast-ec2.xml' %}
{% if env in ['deathstar','hyperdrive','kubernetes']  %}
  {% set hazelcast_file_name = 'hazelcast-local.xml' %}
{% elif cloud_provider == 'gce' %}
  {% set hazelcast_file_name = 'hazelcast-tcp.xml' %}
{% endif %}

{# TOU timeBetweenLegalAcknowledgements #}
{% set time_between_legal_acknowledgements = salt['pillar.get'](pod_defaults + ':time_between_legal_acknowledgements', '604800000') %}
{% set time_between_legal_acknowledgements = salt['pillar.get'](pod_config + ':time_between_legal_acknowledgements', time_between_legal_acknowledgements) %}

{# presence idle time #}
{% set presence_idle_time = salt['pillar.get'](pod_defaults + ':presence_idle_time', '300000') %}
{% set presence_idle_time = salt['pillar.get'](pod_config + ':presence_idle_time', presence_idle_time) %}

{# endpoint expire time #}
{% set endpoint_expire_time = salt['pillar.get'](pod_defaults + ':endpoint_expire_time', '60000') %}
{% set endpoint_expire_time = salt['pillar.get'](pod_config + ':endpoint_expire_time', endpoint_expire_time) %}


{% set relay_mode = salt['pillar.get'](pod_defaults + ':relay_mode', 'SoftHSM') %}
{% set relay_mode = salt['pillar.get'](pod_config + ':relay_mode', relay_mode) %}

{% set relay_kdf = salt['pillar.get'](pod_defaults + ':relay_kdf', 'SHA256') %}
{% set relay_kdf = salt['pillar.get'](pod_config + ':relay_kdf', relay_kdf) %}

{% set enable_hbase_namespace = salt['pillar.get'](pod_defaults + ':enable_hbase_namespace', False) %}
{% set enable_hbase_namespace = salt['pillar.get'](pod_config + ':enable_hbase_namespace', enable_hbase_namespace) %}

{% if enable_hbase_namespace == True %}
{% set hbase_namespace = client_short %}
{% set hbase_namespace = salt['pillar.get'](pod_config + ':hbase_namespace', hbase_namespace) %}
{% else %}
{% set hbase_namespace = '' %}
{% endif %}

{% set message_bus_producer_threadpool_core_size = salt['pillar.get'](pod_defaults + ':message_bus:producer_threadpool_core_size', '100') %}
{% set message_bus_producer_threadpool_core_size = salt['pillar.get'](pod_config + ':message_bus:producer_threadpool_core_size', message_bus_producer_threadpool_core_size) %}

{% set message_bus_producer_threadpool_max_size = salt['pillar.get'](pod_defaults + ':message_bus:producer_threadpool_max_size', '100') %}
{% set message_bus_producer_threadpool_max_size = salt['pillar.get'](pod_config + ':message_bus:producer_threadpool_max_size', message_bus_producer_threadpool_max_size) %}

{% set message_bus_producer_threadpool_queue_rejection = salt['pillar.get'](pod_defaults + ':message_bus:producer_threadpool_queue_rejection', '5') %}
{% set message_bus_producer_threadpool_queue_rejection = salt['pillar.get'](pod_config + ':message_bus:producer_threadpool_queue_rejection', message_bus_producer_threadpool_queue_rejection) %}

{% set message_bus_producer_threadpool_diverge = salt['pillar.get'](pod_defaults + ':message_bus:producer_threadpool_diverge', 'false') %}
{% set message_bus_producer_threadpool_diverge = salt['pillar.get'](pod_config + ':message_bus:producer_threadpool_diverge', message_bus_producer_threadpool_diverge) %}

{% set message_bus_producer_circuitbreaker = salt['pillar.get'](pod_defaults + ':message_bus:producer_circuitbreaker', 'true') %}
{% set message_bus_producer_circuitbreaker = salt['pillar.get'](pod_config + ':message_bus:producer_circuitbreaker', message_bus_producer_circuitbreaker) %}

{% set message_bus_producer_timeout = salt['pillar.get'](pod_defaults + ':message_bus:producer_timeout', '10000') %}
{% set message_bus_producer_timeout = salt['pillar.get'](pod_config + ':message_bus:producer_timeout', message_bus_producer_timeout) %}

{% set message_bus_consumer_timeout = salt['pillar.get'](pod_defaults + ':message_bus:consumer_timeout', '10000') %}
{% set message_bus_consumer_timeout = salt['pillar.get'](pod_config + ':message_bus:consumer_timeout', message_bus_consumer_timeout) %}

{% set message_bus_consumer_threadpool_core_size = salt['pillar.get'](pod_defaults + ':message_bus:consumer_threadpool_core_size', '50') %}
{% set message_bus_consumer_threadpool_core_size = salt['pillar.get'](pod_config + ':message_bus:consumer_threadpool_core_size', message_bus_consumer_threadpool_core_size) %}

{% set message_bus_consumer_threadpool_max_size = salt['pillar.get'](pod_defaults + ':message_bus:consumer_threadpool_max_size', '50') %}
{% set message_bus_consumer_threadpool_max_size = salt['pillar.get'](pod_config + ':message_bus:consumer_threadpool_max_size', message_bus_consumer_threadpool_max_size) %}

{% set message_bus_consumer_threadpool_queue_rejection = salt['pillar.get'](pod_defaults + ':message_bus:consumer_threadpool_queue_rejection', '5') %}
{% set message_bus_consumer_threadpool_queue_rejection = salt['pillar.get'](pod_config + ':message_bus:consumer_threadpool_queue_rejection', message_bus_consumer_threadpool_queue_rejection) %}

{% set message_bus_consumer_threadpool_diverge = salt['pillar.get'](pod_defaults + ':message_bus:consumer_threadpool_diverge', 'false') %}
{% set message_bus_consumer_threadpool_diverge = salt['pillar.get'](pod_config + ':message_bus:consumer_threadpool_diverge', message_bus_consumer_threadpool_diverge) %}

{% set message_bus_consumer_circuitbreaker = salt['pillar.get'](pod_defaults + ':message_bus:consumer_circuitbreaker', 'false') %}
{% set message_bus_consumer_circuitbreaker = salt['pillar.get'](pod_config + ':message_bus:consumer_circuitbreaker', message_bus_consumer_circuitbreaker) %}

{# CP-982 Hystrix integration with Solr - Directory collection #}
{% set search_directory_timeout = salt['pillar.get'](pod_defaults + ':search:directory_timeout', '10000') %}
{% set search_directory_timeout = salt['pillar.get'](pod_config + ':search:directory_timeout', search_directory_timeout) %}

{% set search_directory_threadpool_core_size = salt['pillar.get'](pod_defaults + ':search:directory_threadpool_core_size', '50') %}
{% set search_directory_threadpool_core_size = salt['pillar.get'](pod_config + ':search:directory_threadpool_core_size', search_directory_threadpool_core_size) %}

{% set search_directory_threadpool_max_size = salt['pillar.get'](pod_defaults + ':search:directory_threadpool_max_size', '50') %}
{% set search_directory_threadpool_max_size = salt['pillar.get'](pod_config + ':search:directory_threadpool_max_size', search_directory_threadpool_max_size) %}

{% set search_directory_threadpool_queue_rejection = salt['pillar.get'](pod_defaults + ':search:directory_threadpool_queue_rejection', '5') %}
{% set search_directory_threadpool_queue_rejection = salt['pillar.get'](pod_config + ':search:directory_threadpool_queue_rejection', search_directory_threadpool_queue_rejection) %}

{% set search_directory_threadpool_diverge = salt['pillar.get'](pod_defaults + ':search:directory_threadpool_diverge', 'false') %}
{% set search_directory_threadpool_diverge = salt['pillar.get'](pod_config + ':search:directory_threadpool_diverge', search_directory_threadpool_diverge) %}

{% set search_directory_circuitbreaker = salt['pillar.get'](pod_defaults + ':search:directory_circuitbreaker', 'true') %}
{% set search_directory_circuitbreaker = salt['pillar.get'](pod_config + ':search:directory_circuitbreaker', search_directory_circuitbreaker) %}

{# CP-982 Hystrix integration with Solr - Room collection #}
{% set search_room_timeout = salt['pillar.get'](pod_defaults + ':search:room_timeout', '5000') %}
{% set search_room_timeout = salt['pillar.get'](pod_config + ':search:room_timeout', search_room_timeout) %}

{% set search_room_threadpool_core_size = salt['pillar.get'](pod_defaults + ':search:room_threadpool_core_size', '20') %}
{% set search_room_threadpool_core_size = salt['pillar.get'](pod_config + ':search:room_threadpool_core_size', search_room_threadpool_core_size) %}

{% set search_room_threadpool_max_size = salt['pillar.get'](pod_defaults + ':search:room_threadpool_max_size', '20') %}
{% set search_room_threadpool_max_size = salt['pillar.get'](pod_config + ':search:room_threadpool_max_size', search_room_threadpool_max_size) %}

{% set search_room_threadpool_queue_rejection = salt['pillar.get'](pod_defaults + ':search:room_threadpool_queue_rejection', '5') %}
{% set search_room_threadpool_queue_rejection = salt['pillar.get'](pod_config + ':search:room_threadpool_queue_rejection', search_room_threadpool_queue_rejection) %}

{% set search_room_threadpool_diverge = salt['pillar.get'](pod_defaults + ':search:room_threadpool_diverge', 'false') %}
{% set search_room_threadpool_diverge = salt['pillar.get'](pod_config + ':search:room_threadpool_diverge', search_room_threadpool_diverge) %}

{% set search_room_circuitbreaker = salt['pillar.get'](pod_defaults + ':search:room_circuitbreaker', 'true') %}
{% set search_room_circuitbreaker = salt['pillar.get'](pod_config + ':search:room_circuitbreaker', search_room_circuitbreaker) %}

{# CP-982 Hystrix integration with Solr - social message collection #}
{% set search_social_message_timeout = salt['pillar.get'](pod_defaults + ':search:social_message_timeout', '20000') %}
{% set search_social_message_timeout = salt['pillar.get'](pod_config + ':search:social_message_timeout', search_social_message_timeout) %}

{% set search_social_message_threadpool_core_size = salt['pillar.get'](pod_defaults + ':search:social_message_threadpool_core_size', '100') %}
{% set search_social_message_threadpool_core_size = salt['pillar.get'](pod_config + ':search:social_message_threadpool_core_size', search_social_message_threadpool_core_size) %}

{% set search_social_message_threadpool_max_size = salt['pillar.get'](pod_defaults + ':search:social_message_threadpool_max_size', '100') %}
{% set search_social_message_threadpool_max_size = salt['pillar.get'](pod_config + ':search:social_message_threadpool_max_size', search_social_message_threadpool_max_size) %}

{% set search_social_message_threadpool_queue_rejection = salt['pillar.get'](pod_defaults + ':search:social_message_threadpool_queue_rejection', '5') %}
{% set search_social_message_threadpool_queue_rejection = salt['pillar.get'](pod_config + ':search:social_message_threadpool_queue_rejection', search_social_message_threadpool_queue_rejection) %}

{% set search_social_message_threadpool_diverge = salt['pillar.get'](pod_defaults + ':search:social_message_threadpool_diverge', 'false') %}
{% set search_social_message_threadpool_diverge = salt['pillar.get'](pod_config + ':search:social_message_threadpool_diverge', search_social_message_threadpool_diverge) %}

{% set search_social_message_circuitbreaker = salt['pillar.get'](pod_defaults + ':search:social_message_circuitbreaker', 'true') %}
{% set search_social_message_circuitbreaker = salt['pillar.get'](pod_config + ':search:social_message_circuitbreaker', search_social_message_circuitbreaker) %}

{% set hbase_client_retries = salt['pillar.get'](pod_defaults + ':hbase_client_retries', "1") %}
{% set hbase_client_retries = salt['pillar.get'](pod_config   + ':hbase_client_retries', hbase_client_retries) %}

{% set hbase_rpc_timeout = salt['pillar.get'](pod_defaults + ':hbase_rpc_timeout', "10000") %}
{% set hbase_rpc_timeout = salt['pillar.get'](pod_config   + ':hbase_rpc_timeout', hbase_rpc_timeout) %}

{% set hbase_rpc_shrt_op_timeout = salt['pillar.get'](pod_defaults + ':hbase_rpc_shrt_op_timeout', "5000") %}
{% set hbase_rpc_shrt_op_timeout = salt['pillar.get'](pod_config   + ':hbase_rpc_shrt_op_timeout', hbase_rpc_shrt_op_timeout) %}

{% set hbase_client_scanner_timeout = salt['pillar.get'](pod_defaults + ':hbase_client_scanner_timeout', "60000") %}
{% set hbase_client_scanner_timeout = salt['pillar.get'](pod_config   + ':hbase_client_scanner_timeout', hbase_client_scanner_timeout) %}

{% set validate_cipher_text_through_rlp = salt['pillar.get'](pod_defaults + ':validate_cipher_text_through_rlp', 'false') %}
{% set validate_cipher_text_through_rlp = salt['pillar.get'](pod_config   + ':validate_cipher_text_through_rlp', validate_cipher_text_through_rlp) %}

{% set gcp_bigtable_auth_file = salt['pillar.get'](pod_defaults + ':bigtable:auth_file', 'gcp/bigtable.json') %}
{% set gcp_bigtable_auth_file = salt['pillar.get'](pod_config + ':bigtable:auth_file', gcp_bigtable_auth_file) %}

{% set gcp_bigtable_instance_id = salt['pillar.get'](pod_defaults + ':bigtable:instance_id', '') %}
{% set gcp_bigtable_instance_id = salt['pillar.get'](pod_config + ':bigtable:instance_id', gcp_bigtable_instance_id) %}

{% set gcp_bigtable_namespace = salt['pillar.get'](pod_config + ':bigtable:namespace', client_short) %}

{% set gcp_bigtable_project =  salt['pillar.get'](pod_defaults + ':bigtable:project', 'localdev') %}
{% set gcp_bigtable_project =  salt['pillar.get'](pod_config + ':bigtable:project', gcp_bigtable_project) %}

{% set gcp_bigtable_profile = salt['pillar.get'](pod_defaults + ':bigtable:profile', 'default') %}
{% set gcp_bigtable_profile = salt['pillar.get'](pod_config + ':bigtable:profile', gcp_bigtable_profile) %}

{% set gcp_bigtable_channel_number = salt['pillar.get'](pod_defaults + ':bigtable:channel_number', '') %}
{% set gcp_bigtable_channel_number = salt['pillar.get'](pod_config + ':bigtable:channel_number', gcp_bigtable_channel_number) %}

{% set gcp_bigtable_keepalive_interval = salt['pillar.get'](pod_defaults + ':bigtable:keepalive_interval', '') %}
{% set gcp_bigtable_keepalive_interval = salt['pillar.get'](pod_config + ':bigtable:keepalive_interval', gcp_bigtable_keepalive_interval) %}

{% set persistence_provider = salt['pillar.get'](pod_defaults + ':persistence_provider', 'hbase') %}
{% set persistence_provider = salt['pillar.get'](pod_config + ':persistence_provider', persistence_provider) %}

{% set global_persistence_provider = salt['pillar.get'](pod_defaults + ':global_persistence_provider', 'hbase') %}
{% set global_persistence_provider = salt['pillar.get'](pod_config + ':global_persistence_provider', global_persistence_provider) %}

{% set gcp_region_map = salt['pillar.get'](pod_defaults +':gcp_region_map', {}) %}
{% set gcp_region_map = salt['pillar.get'](pod_config + ':gcp_region_map', gcp_region_map) %}
{% set gcp_region = gcp_region_map[pod_region] %}

{% set gcp_sdu = salt['pillar.get'](pod_defaults +':gcp_sdu', none) %}
{% set gcp_sdu = salt['pillar.get'](pod_config + ':gcp_sdu', gcp_sdu) %}
{% if gcp_sdu is none %}
  {% set gcp_sdu = vanity_name %}
{% endif %}

{% set gcp_bigtable_instance = 'btb-' + env + '-' + gcp_region + '-sbe-' + gcp_sdu %}

{% set sftp_host = elb_external + '-tools' + domain %}

{% set sftp_username = salt['pillar.get'](pod_config + ':content_export_user') %}
{% if sftp_username is not defined or content_export_user == '' %}
{% set sftp_username = salt['pillar.get'](pod_defaults + ':content_export_user') %}
{% endif %}
{% if sftp_username is not defined or sftp_username == '' %}
{% set sftp_username = client_short + '-contentexport' %}
{% endif %}

{# ESDS-527 Add "relay/allowRenewals" in Salt template to update Zookeeper properties #}
{% set allow_renewals = salt['pillar.get'](pod_defaults + ':allow_renewals', True) %}
{% set allow_renewals = salt['pillar.get'](pod_config + ':allow_renewals', allow_renewals) %}

{# FPT-3897 Add "pod/federationBotIds" in Salt template to update Zookeeper properties #}
{% set federation_bot_ids = salt['pillar.get'](pod_defaults + ':federation_bot_ids', '') %}
{% set federation_bot_ids = salt['pillar.get'](pod_config   + ':federation_bot_ids', federation_bot_ids) %}

{#####################################}
{# add new variables above this line #}
{#####################################}

{# final overrides for kubernetes -- section begin #}
{% if saltenv == 'kubernetes' %}
  {% set elb_external_full_host = elb_external %}
  {% set km_external_full_host = km_external %}
  {% set elb_internal_full_host = elb_internal %}
  {% set xpod_port = salt['grains.get']('xpod_port', '8992') %}
  {% set xpod_servers = salt['grains.get']('xpod_servers', '') %}
{% endif %}
{# final overrides for kubernetes -- section end #}

{# NOTE: only run this state when: #}
{#       - this node is a designated 'zk_boot' node #}
{#       - the matching recipe file is available #}
{% set zk_boot = salt['grains.get']('zk_boot', False) %}
{% if zk_boot == True %} #{
{% if salt['file.file_exists'](zk_recipe_file) %} #{

zk_config_gen2_starting:
  cmd.run:
    - name: "echo pod_config {{ pod_config }}"

zk_config_gen2_test0:
  cmd.run:
    - name: "echo old_pod {{ old_pod }}"

zk_config_gen2_test1:
  cmd.run:
    - name: "echo pod_id {{ pod_id }}"

zk_config_gen2_test1a:
  cmd.run:
    - name: "echo pod_eid {{ pod_eid }}"

zk_config_gen2_test2:
  cmd.run:
    - name: "echo uploader_key {{ uploader_access_key }}"

zk_config_gen2_test3:
  cmd.run:
    - name: "echo legacy_name {{ zk_s3_legacy_bucket }}"

zk_config_gen2_test4:
  cmd.run:
    - name: "echo vers_major {{ vers_major }}"

zk_config_gen2_test5:
  cmd.run:
    - name: "echo vers_minor {{ vers_minor }}"

zk_config_gen2_test6:
  cmd.run:
    - name: "echo vers_patch {{ vers_patch }}"

zk_config_gen2_test7:
  cmd.run:
    - name: "echo es clustername {{ clustername }}"

zk_config_gen2_test8:
  cmd.run:
    - name: "echo dir_client_read_timeout {{ dir_client_read_timeout }}"

zk_config_gen2_dcm_dir:
  file.directory:
    - name: {{ dcm_dir }}
    - user: {{ user }}
    - group: {{ group }}

zk_config_gen2_context_header:
  file.managed:
    - name: {{ context_header_file }}
    - source: salt://zk/files/context_header.jinja

zk_config_gen2_recipe_add_context:
  cmd.run:
    - name: cat {{ context_header_file }} {{ zk_recipe_file }} > {{ zk_recipe_file_with_context }}

zk_config_gen2_save_last:
  cmd.run:
    - name: cp -p {{ zk_config_file }} /{{ zk_config_file }}.last
    - unless: test ! -e {{ zk_config_file }}

zk_config_gen2_recipe:
  file.managed:
    - name: {{ zk_config_file }}
    - source: {{ zk_recipe_file_with_context }}
    - mode: 600
    - template: jinja
    - defaults:
        REPLACE_ME_ALLOW_RENEWALS: '{{ allow_renewals|lower }}'
        REPLACE_ME_HOSTNAME: '{{ hostname }}'
        REPLACE_ME_DOMAIN: '{{ domain }}'
        REPLACE_ME_ELB_EXTERNAL: '{{ elb_external_full_host }}'
        REPLACE_ME_ELB_INTERNAL: '{{ elb_internal_full_host }}'
        REPLACE_ME_BUCKET_AVATARS: '{{ bucket_avatars }}'
        REPLACE_ME_BUCKET_PRESENCE: '{{ bucket_presence }}'
        REPLACE_ME_BUCKET_UPLOADS: '{{ bucket_uploads }}'
        REPLACE_ME_ES_CLUSTERNAME: '{{ clustername|upper() }}'
        REPLACE_ME_FTP_ADMIN: '{{ ftp_admin }}'
        REPLACE_ME_FTP_ADMIN_PW: '{{ ftp_admin_pw }}'
        REPLACE_ME_FTP_USER: '{{ ftp_user }}'
        REPLACE_ME_FTP_USER_PW: '{{ ftp_user_pw }}'
        REPLACE_ME_CREME_APP_NAME: '{{ old_pod|upper() }}'
        REPLACE_ME_FTP_CREME_USER: '{{ ftp_creme_user }}'
        REPLACE_ME_FTP_CREME_USER_PW: '{{ ftp_creme_user_pw }}'
        REPLACE_ME_HSM_KEYSTORE: '{{ hsm_keystore }}'
        REPLACE_ME_HSM_KEYSTORE_PW: '{{ hsm_keystore_pw }}'
        REPLACE_ME_KAFKA_BROKERS: '{{ kafka_brokers }}'
        REPLACE_ME_KEYMANAGER_URL: '{{ km_external_full_host }}'
        REPLACE_ME_MONGO_SERVERS: '{{ mongo_servers }}'
        REPLACE_ME_MONGO_AUTH_TYPE: '{{ mongo_auth_type }}'
        REPLACE_ME_MONGO_AUTH_USERNAME: '{{ mongo_auth_username }}'
        REPLACE_ME_MONGO_AUTH_PASSWORD: '{{ mongo_auth_password }}'
        REPLACE_ME_MON_GRAPHITE_URI: '{{ mon_graphite_uri }}'
        REPLACE_ME_MON_GRAPHITE_PORT: '{{ mon_graphite_port }}'
        REPLACE_ME_MON_STATSD_URI: '{{ mon_statsd_uri }}'
        REPLACE_ME_MON_STATSD_PORT: '{{ mon_statsd_port }}'
        REPLACE_ME_POD: '{{ old_pod }}'
        REPLACE_ME_POD_NAME: '{{ pod_name }}'
        REPLACE_ME_POD_ENV: '{{ env|upper() }}'
        REPLACE_ME_POD_ID: '{{ pod_id }}'
        REPLACE_ME_RETENTION_FORMAT: '{{ retention_format or "''" }}'
        REPLACE_ME_SOLR_INDEX_URL: '{{ solr_index_url }}'
        REPLACE_ME_SOLR_QUERY_URL: '{{ solr_query_url }}'
        REPLACE_ME_UPLOADER_ACCESS_KEY: '{{ uploader_access_key }}'
        REPLACE_ME_UPLOADER_SECRET_KEY: '{{ uploader_secret_key }}'
        REPLACE_ME_VERS_MAJOR: '{{ vers_major }}'
        REPLACE_ME_VERS_MINOR: '{{ vers_minor }}'
        REPLACE_ME_VERS_PATCH: '{{ vers_patch }}'
        REPLACE_ME_ZK_QUORUM: '{{ zk_quorum }}'
        REPLACE_ME_ZK_QUORUM_HBASE: '{{ zk_quorum_hbase }}'
        REPLACE_ME_ZK_QUORUM_KAFKA: '{{ zk_quorum_kafka }}'
        REPLACE_ME_BUCKET_INSTALLER: '{{ bucket_installer }}'
        REPLACE_ME_STORAGE_KEY: '{{ storage_key }}'
        REPLACE_ME_KEYMANAGER_PW: '{{ keymanager_pw }}'
        REPLACE_ME_RELAY_ENTITY_KEY: '{{ relay_entity_key }}'
        REPLACE_ME_DIR_BASE_URI: '{{ dir_base_uri }}'
        REPLACE_ME_DIR_API_KEY: '{{ dir_api_key }}'
        REPLACE_ME_FROM_EMAIL: '{{ from_email }}'
        REPLACE_ME_FROM_EMAIL_INTERNAL: '{{ from_email_internal }}'
        REPLACE_ME_POD_ID_EXTERNAL: '{{ pod_eid }}'
        REPLACE_ME_JWT_PEM_PUBLIC_KEY: '{{ jwt_pem_public }}'
        REPLACE_ME_JWT_PEM_PRIVATE_KEY: '{{ jwt_pem_private }}'
        REPLACE_ME_APIGATEWAY_TOKEN_SECRET: '{{ apigateway_token_secret }}'
        REPLACE_ME_XPOD_PORT: '{{ xpod_port }}'
        REPLACE_ME_LIST_OF_ROUTER_HOST_NAMES_COMMA_SEPARATED: "{{ xpod_servers }}"
        REPLACE_ME_MARKETO_CLIENT_ID: '{{ marketo_client_id }}'
        REPLACE_ME_MARKETO_CLIENT_SECRET: '{{ marketo_client_secret }}'
        REPLACE_ME_MARKETO_CLIENT_URI: '{{ marketo_client_uri }}'
        REPLACE_ME_IB_STORE_TYPE: '{{ ib_store_type }}'
        REPLACE_ME_TWILIO_ACCOUNT_SID: '{{ twilio_account_sid }}'
        REPLACE_ME_TWILIO_AUTH_TOKEN: '{{ twilio_auth_token }}'
        REPLACE_ME_TWILIO_NUMBER: '{{ twilio_number }}'
        REPLACE_ME_MESSAGING_SERVICE_SID: '{{ twilio_messaging_sid }}'
        REPLACE_ME_PUBLIC_POD: '{{ public_pod|lower }}'
        REPLACE_ME_APP_METRICS_ACTIVE_LEVEL: '{{ app_metrics }}'
        REPLACE_ME_ENDPOINT_COUNT: '250'
        REPLACE_ME_PROXY_COUNT: '250'
        REPLACE_ME_HAZELCAST_FILE: '{{ hazelcast_file_name }}'
        REPLACE_ME_CONTENT_EXPORT_USER: '{{ content_export_user }}'
        REPLACE_ME_GLOBAL_BUCKET_AVATARS: '{{ global_avatar_bucket }}'
        REPLACE_ME_FOLDER_AVATARS: '{{ avatars_folder_name }}'
        REPLACE_ME_AVATARS_ACCESS_KEY: '{{ avatars_access_key }}'
        REPLACE_ME_AVATARS_SECRET_KEY: '{{ avatars_secret_key }}'
        REPLACE_ME_FILE_SHARING_DISCLAIMER_REQUIRED: '{{ file_sharing_disclaimer|lower }}'
        REPLACE_ME_ADMIN_USERS: '{{ admin_users }}'
        REPLACE_ME_DIR_CLIENT_READ_TIMEOUT: '{{ dir_client_read_timeout }}'
        REPLACE_ME_DIR_CLIENT_MAX_CONNECTIONS_TOTAL: '{{ dir_client_connections_total }}'
        REPLACE_ME_DIR_CLIENT_MAX_CONNECTIONS_PER_ROUTE: '{{ dir_client_connections_per_route }}'
        REPLACE_ME_DIR_USER_CONNECTIONS_PENDING_OUTGOING_LIMIT: '{{ user_connections_pending_outgoing_limit }}'
        REPLACE_ME_SLAVE_PRESENCE: '{{ slave_presence|lower }}'
        REPLACE_ME_ENFORCE_POST_MESSAGE_LENGTH_CHECK: '{{ enforce_post_message_length_check|lower }}'
        REPLACE_ME_CAN_SHOW_HISTORY: '{{ can_show_history|lower }}'
        REPLACE_ME_CEP: '{{ cep|lower }}'
        REPLACE_ME_CEP_SPONSOR_POD_ID: '{{ cep_sponsor_pod_id }}'
        REPLACE_ME_MY_CEP_POD_IDS: '{{ my_cep_podIds }}'
        REPLACE_ME_KM_ISSUING_CA: '{{ km_issuing_ca|lower }}'
        REPLACE_ME_EXTERNAL_ACCESS_KEY: '{{ global_file_access_key }}'
        REPLACE_ME_EXTERNAL_SECRET_KEY: '{{ global_file_secret_key }}'
        REPLACE_ME_BUCKET_EXTERNAL: '{{ global_file_bucket }}'
        REPLACE_ME_GCP_PROJECT_ID: '{{ gce_project_id }}'
        REPLACE_ME_STORAGE_SERVICE_ACCOUNT_NAME: '{{ gce_storage_account_name }}'
        REPLACE_ME_STORAGE_SERVICE_ACCOUNT_PRIVATE_KEY: '{{ gce_storage_account_private_key }}'
        REPLACE_ME_HAZELCAST_SERVICE_ACCOUNT_NAME: '{{ gce_hazelcast_account_name }}'
        REPLACE_ME_HAZELCAST_SERVICE_ACCOUNT_PRIVATE_KEY: '{{ gce_hazelcast_account_private_key }}'
        REPLACE_ME_HAZELCAST_LICENSE_KEY: '{{ hazelcast_license_key }}'
        REPLACE_ME_SENDGRID_API_KEY: '{{ sendgrid_api_key }}'
        REPLACE_ME_ENFORCE_CSRF_VALIDATION: '{{ enforce_csrf_validation|lower }}'
        REPLACE_ME_BUCKET_CECL: '{{ bucket_cecl }}'
        REPLACE_ME_CECL_AWS_ACCESS_KEY: '{{ aws_cecl_storage_access_key }}'
        REPLACE_ME_CECL_AWS_SECRET_KEY: '{{ aws_cecl_storage_secret_key }}'
        REPLACE_ME_CECL_GCP_STORAGE_PRIVATE_KEY: '{{ gce_cecl_storage_private_key }}'
        REPLACE_ME_CECL_GCP_STORAGE_ACCOUNT_NAME: '{{ gce_cecl_storage_account_name }}'
        REPLACE_ME_CECL_GCP_PROJECT_ID: '{{ gce_project_id }}'
        REPLACE_ME_MONGO_READ_CONCERN: '{{ mongo_dbReadPreference }}'
        REPLACE_ME_MONGO_WRITE_CONCERN: '{{ mongo_dbWritePreference }}'
        REPLACE_ME_DATAQUERY_RATE_LIMIT: '{{ dataquery_rateLimit }}'
        REPLACE_ME_DATAQUERY_RETRY_IN_SECS: '{{ dataquery_retry_seconds }}'
        REPLACE_ME_TQS_SCALE_DOWN_LATENCY_MILLIS: '{{ threadquery_scale_down_latency }}'
        REPLACE_ME_TQS_MIN_PERMITS: '{{ threadquery_min_permits }}'
        REPLACE_ME_TQS_MAX_PERMITS: '{{ threadquery_max_permits }}'
        REPLACE_ME_FILTERQUERY_SCALE_DOWN_LATENCY_MILLIS: '{{ filterquery_scale_down_latency }}'
        REPLACE_ME_FILTERQUERY_MIN_PERMITS: '{{ filterquery_min_permits }}'
        REPLACE_ME_FILTERQUERY_MAX_PERMITS: '{{ filterquery_max_permits }}'
        REPLACE_ME_ACCOUNT_SCALE_DOWN_LATENCY_MILLIS: '{{ account_scale_down_latency }}'
        REPLACE_ME_ACCOUNT_MIN_PERMITS: '{{ account_min_permits }}'
        REPLACE_ME_ACCOUNT_MAX_PERMITS: '{{ account_max_permits }}'
        REPLACE_ME_DEACTIVATED_CONVERSATIONS_LOW_PRIORITY_RETRY_AFTER_SECONDS: '{{ deactivated_conversations_low_priority_retry_after_seconds }}'
        REPLACE_ME_DEACTIVATED_CONVERSATIONS_HIGH_PRIORITY_RETRY_AFTER_SECONDS: '{{ deactivated_conversations_high_priority_retry_after_seconds }}'
        REPLACE_ME_DEACTIVATED_CONVERSATIONS_SCALE_DOWN_LATENCY_MILLIS: '{{ deactivated_conversations_scale_down_latency }}'
        REPLACE_ME_DEACTIVATED_CONVERSATIONS_MIN_PERMITS: '{{ deactivated_conversations_min_permits }}'
        REPLACE_ME_DEACTIVATED_CONVERSATIONS_MAX_PERMITS: '{{ deactivated_conversations_max_permits }}'
        REPLACE_ME_PRESENCE_IDLE_TIME: '{{ presence_idle_time }}'
        REPLACE_ME_ENDPOINT_EXPIRE_TIME: '{{ endpoint_expire_time }}'
        REPLACE_ME_ELK_CLUSTER_ENDPOINT: '{{ elk_url }}'
        REPLACE_ME_ES_PEOPLE_ENABLED: '{{ elasticsearch_people_enabled }}'
        REPLACE_ME_ES_PEOPLE_CLUSTER_HOSTNAME: '{{ elasticsearch_people_hostname }}'
        REPLACE_ME_ES_PEOPLE_CLUSTER_PORT: '{{ elasticsearch_people_port }}'
        REPLACE_ME_ES_PEOPLE_NAMESPACE: '{{ elasticsearch_people_namespace }}'
        REPLACE_ME_ES_ROOM_ENABLED: '{{ elasticsearch_room_enabled }}'
        REPLACE_ME_ES_ROOM_CLUSTER_HOSTNAME: '{{ elasticsearch_room_hostname }}'
        REPLACE_ME_ES_ROOM_CLUSTER_PORT: '{{ elasticsearch_room_port }}'
        REPLACE_ME_ES_ROOM_NAMESPACE: '{{ elasticsearch_room_namespace }}'
        REPLACE_ME_ES_SOCIALMSG_ENABLED: '{{ elasticsearch_social_message_enabled }}'
        REPLACE_ME_ES_SOCIALMSG_CLUSTER_HOSTNAME: '{{ elasticsearch_social_message_hostname }}'
        REPLACE_ME_ES_SOCIALMSG_CLUSTER_PORT: '{{ elasticsearch_social_message_port }}'
        REPLACE_ME_ES_SOCIALMSG_NAMESPACE: '{{ elasticsearch_social_message_namespace }}'
        REPLACE_ME_RELAY_MODE: '{{ relay_mode }}'
        REPLACE_ME_RELAY_KDF: '{{ relay_kdf }}'
        REPLACE_ME_HBASE_NAMESPACE: '{{ hbase_namespace }}'
        REPLACE_ME_MSG_BUS_PROVIDER: '{{ message_bus_provider }}'
        REPLACE_ME_XPOD_MSG_BUS_PROVIDER: '{{ xpod_message_bus_provider }}'
        REPLACE_ME_XPOD_MSG_BUS_IMPL_CLASS: '{{ xpod_message_bus_impl_class }}'
        REPLACE_ME_MSG_BUS_USE_ENCRYPTION: '{{ message_bus_use_encryption }}'
        REPLACE_ME_MSG_BUS_ENCRYPTION_KEY: '{{ message_bus_encryption_key }}'
        REPLACE_ME_XPOD_SNSSQS_ENCRYPTION_KEY: '{{ xpod_snssqs_encryption_key }}'
        REPLACE_ME_MSG_BUS_IMPL_CLASS: '{{ message_bus_impl_class }}'
        REPLACE_ME_MSG_BUS_NAMESPACE: '{{ message_bus_namespace }}'
        REPLACE_ME_ZK_GOOGLE_PUBSUB_PROJECT_ID: '{{ pubsub_project_id }}'
        REPLACE_ME_ZK_GOOGLE_PUBSUB_APPLICATION_NAME: '{{ pubsub_application_name }}'
        REPLACE_ME_ZK_GOOGLE_PUBSUB_PRIVATE_KEY_ID: '{{ pubsub_private_key_id }}'
        REPLACE_ME_ZK_GOOGLE_PUBSUB_PRIVATE_KEY: '{{ pubsub_private_key }}'
        REPLACE_ME_ZK_GOOGLE_PUBSUB_CLIENT_EMAIL: '{{ pubsub_client_email }}'
        REPLACE_ME_ZK_GOOGLE_PUBSUB_TOKEN_URI: '{{ pubsub_token_uri }}'
        REPLACE_ME_ZK_GOOGLE_PUBSUB_HTTP_REQUEST_TIMEOUT_CONSUMER: '{{ pubsub_timeout_consumer }}'
        REPLACE_ME_ZK_GOOGLE_PUBSUB_HTTP_REQUEST_TIMEOUT_PRODUCER: '{{ pubsub_timeout_producer }}'
        REPLACE_ME_ZK_GOOGLE_PUBSUB_HTTP_REQUEST_TIMEOUT_HEALTHCHECK: '{{ pubsub_timeout_healthcheck }}'
        REPLACE_ME_ZK_GOOGLE_PUBSUB_DEAD_LETTER_QUEUE_THRESHOLD: '{{ pubsub_dead_letter_queue_threshold }}'
        REPLACE_ME_ZK_GOOGLE_PUBSUB_ACK_DEADLINE: '{{ pubsub_ack_deadline }}'
        REPLACE_ME_ZK_GOOGLE_PUBSUB_ERROR_ACK_DEADLINE: '{{ pubsub_error_ack_deadline }}'
        REPLACE_ME_SNSSQS_AWS_ACCESS_KEY_ID: '{{ snssqs_aws_access_key_id }}'
        REPLACE_ME_SNSSQS_AWS_SECRET_KEY: '{{ snssqs_aws_secret_key }}'
        REPLACE_ME_SNSSQS_AWS_REGION_NAME: '{{ snssqs_region }}'
        REPLACE_ME_XPOD_SNSSQS_AWS_REGION_NAME: '{{ xpod_snssqs_region }}'
        REPLACE_ME_SNSSQS_S3_LARGE_MESSAGE_BUCKET_NAME: '{{ snssqs_message_bucket_name }}'
        REPLACE_ME_SNSSQS_RECEIVE_MESSAGE_WAIT_TIME_SECONDS: '{{ snssqs_receive_message_wait_time }}'
        REPLACE_ME_SNSSQS_MESSAGE_RETENTION_PERIOD: '{{ snssqs_message_retention_period }}'
        REPLACE_ME_SNSSQS_VISIBILITY_TIMEOUT: '{{ snssqs_visibility_timeout }}'
        REPLACE_ME_SNSSQS_VISIBILITY_TIMEOUT_ON_ERROR: '{{ snssqs_visibility_timeout_on_error }}'
        REPLACE_ME_XPOD_EXT_NETTY_PUBSUB_THREAD_COUNT: '{{ xpod_ext_netty_pubsub_thread_count }}'
        REPLACE_ME_XPOD_SNSSQS_VISIBILITY_TIMEOUT: '{{ xpod_snssqs_visibility_timeout }}'
        REPLACE_ME_XPOD_SNSSQS_VISIBILITY_TIMEOUT_ON_ERROR: '{{ xpod_snssqs_visibility_timeout_on_error }}'
        REPLACE_ME_SNSSQS_MAX_NUMBER_OF_MESSAGES: '{{ snssqs_max_number_of_messages }}'
        REPLACE_ME_SNSSQS_DEAD_LETTER_QUEUE_THRESHOLD: '{{ snssqs_dead_letter_queue_threshold }}'
        REPLACE_ME_HSM_PARTITION_NAME: '{{ hsm_partition_name }}'
        REPLACE_ME_HSM_PARTITION_PW: '{{ hsm_partition_pw }}'
        REPLACE_ME_PRODUCER_THREAD_POOL_CORE_SIZE: '{{ message_bus_producer_threadpool_core_size }}'
        REPLACE_ME_PRODUCER_THREAD_POOL_MAX_SIZE: '{{ message_bus_producer_threadpool_max_size }}'
        REPLACE_ME_PRODUCER_THREAD_POOL_QUEUE_REJECTION: '{{ message_bus_producer_threadpool_queue_rejection }}'
        REPLACE_ME_PRODUCER_THREAD_POOL_DIVERGE: '{{ message_bus_producer_threadpool_diverge }}'
        REPLACE_ME_PRODUCER_CIRCUIT_BREAKER: '{{ message_bus_producer_circuitbreaker }}'
        REPLACE_ME_PRODUCER_TIMEOUT: '{{ message_bus_producer_timeout }}'
        REPLACE_ME_CONSUMER_TIMEOUT: '{{ message_bus_consumer_timeout }}'
        REPLACE_ME_CONSUMER_THREAD_POOL_CORE_SIZE: '{{ message_bus_consumer_threadpool_core_size }}'
        REPLACE_ME_CONSUMER_THREAD_POOL_MAX_SIZE: '{{ message_bus_consumer_threadpool_max_size }}'
        REPLACE_ME_CONSUMER_THREAD_POOL_QUEUE_REJECTION: '{{ message_bus_consumer_threadpool_queue_rejection }}'
        REPLACE_ME_CONSUMER_THREAD_POOL_DIVERGE: '{{ message_bus_consumer_threadpool_diverge }}'
        REPLACE_ME_CONSUMER_CIRCUIT_BREAKER: '{{ message_bus_consumer_circuitbreaker }}'
        REPLACE_ME_SEARCH_DIRECTORY_TIMEOUT: '{{ search_directory_timeout }}'
        REPLACE_ME_SEARCH_DIRECTORY_THREAD_POOL_CORE_SIZE: '{{ search_directory_threadpool_core_size }}'
        REPLACE_ME_SEARCH_DIRECTORY_THREAD_POOL_MAX_SIZE: '{{ search_directory_threadpool_max_size }}'
        REPLACE_ME_SEARCH_DIRECTORY_THREAD_POOL_QUEUE_REJECTION: '{{ search_directory_threadpool_queue_rejection }}'
        REPLACE_ME_SEARCH_DIRECTORY_THREAD_POOL_DIVERGE: '{{ search_directory_threadpool_diverge }}'
        REPLACE_ME_SEARCH_DIRECTORY_CIRCUIT_BREAKER: '{{ search_directory_circuitbreaker }}'
        REPLACE_ME_SEARCH_ROOM_TIMEOUT: '{{ search_room_timeout }}'
        REPLACE_ME_SEARCH_ROOM_THREAD_POOL_CORE_SIZE: '{{ search_room_threadpool_core_size }}'
        REPLACE_ME_SEARCH_ROOM_THREAD_POOL_MAX_SIZE: '{{ search_room_threadpool_max_size }}'
        REPLACE_ME_SEARCH_ROOM_THREAD_POOL_QUEUE_REJECTION: '{{ search_room_threadpool_queue_rejection }}'
        REPLACE_ME_SEARCH_ROOM_THREAD_POOL_DIVERGE: '{{ search_room_threadpool_diverge }}'
        REPLACE_ME_SEARCH_ROOM_CIRCUIT_BREAKER: '{{ search_room_circuitbreaker }}'
        REPLACE_ME_SEARCH_SOCIALMSG_TIMEOUT: '{{ search_social_message_timeout }}'
        REPLACE_ME_SEARCH_SOCIALMSG_THREAD_POOL_CORE_SIZE: '{{ search_social_message_threadpool_core_size }}'
        REPLACE_ME_SEARCH_SOCIALMSG_THREAD_POOL_MAX_SIZE: '{{ search_social_message_threadpool_max_size }}'
        REPLACE_ME_SEARCH_SOCIALMSG_THREAD_POOL_QUEUE_REJECTION: '{{ search_social_message_threadpool_queue_rejection }}'
        REPLACE_ME_SEARCH_SOCIALMSG_THREAD_POOL_DIVERGE: '{{ search_social_message_threadpool_diverge }}'
        REPLACE_ME_SEARCH_SOCIALMSG_CIRCUIT_BREAKER: '{{ search_social_message_circuitbreaker }}'
        REPLACE_ME_HBASE_CLIENT_RETRIES: '{{ hbase_client_retries }}'
        REPLACE_ME_HBASE_RPC_TIMEOUT: '{{ hbase_rpc_timeout }}'
        REPLACE_ME_HBASE_RPC_SHRT_OP_TIMEOUT: '{{ hbase_rpc_shrt_op_timeout }}'
        REPLACE_ME_HBASE_CLIENT_SCANNER_TIMEOUT_PERIOD: '{{ hbase_client_scanner_timeout }}'
        REPLACE_ME_VALIDATE_CIPHER_TEXT: '{{ validate_cipher_text_through_rlp }}'
        REPLACE_ME_ELK_NAMESPACE: ''
        REPLACE_ME_MONGO_NAMESPACE: ''
        REPLACE_ME_GCP_BIGTABLE_AUTH_FILE: '{{ gcp_bigtable_auth_file }}'
        REPLACE_ME_GCP_BIGTABLE_INSTANCE_ID: '{{ gcp_bigtable_instance_id }}'
        REPLACE_ME_GCP_BIGTABLE_NAMESPACE: '{{ gcp_bigtable_namespace }}'
        REPLACE_ME_GCP_BIGTABLE_ROW_NAMESPACE: '{{ pod_id }}'
        REPLACE_ME_GCP_BIGTABLE_PROJECT: '{{ gcp_bigtable_project }}'
        REPLACE_ME_GCP_BIGTABLE_INSTANCE: '{{ gcp_bigtable_instance }}'
        REPLACE_ME_GCP_BIGTABLE_PROFILE: '{{ gcp_bigtable_profile }}'
        REPLACE_ME_GCP_BIGTABLE_CHANNEL_COUNT: '{{ gcp_bigtable_channel_number }}'
        REPLACE_ME_GCP_BIGTABLE_KEEPALIVE_INTERVAL: '{{ gcp_bigtable_keepalive_interval }}'
        REPLACE_ME_PERSISTENCE_PROVIDER: '{{ persistence_provider }}'
        REPLACE_ME_GLOBAL_PERSISTENCE_PROVIDER: '{{ global_persistence_provider }}'
        REPLACE_ME_DLP_SYMPROXY_TIMEOUT: '{{ dlp_symproxy_timeout }}'
        REPLACE_ME_DLP_SYMPROXY_1MB_TIMEOUT: '{{ dlp_symproxy_1mb_timeout }}'
        REPLACE_ME_DLP_SYMPROXY_5MB_TIMEOUT: '{{ dlp_symproxy_5mb_timeout }}'
        REPLACE_ME_DLP_SYMPROXY_MORE_THAN_5MB_TIMEOUT: '{{ dlp_symproxy_more_than_5mb_timeout }}'
        REPLACE_ME_MAX_ROOM_SIZE: '{{ max_room_size }}'
        REPLACE_ME_SFTP_HOST: '{{ sftp_host }}'
        REPLACE_ME_SFTP_USERNAME: '{{ sftp_username }}'
        REPLACE_ME_SFTP_PORT: '22'
        REPLACE_ME_DLP_CACHE_DURATION_EFPOLICY: '{{ dlp_cache_duration_efpolicy }}'
        REPLACE_ME_DLP_CACHE_DURATION_EFWHITELIST: '{{ dlp_cache_duration_efwhitelist }}'
        REPLACE_ME_DLP_CACHE_DURATION_EFCONFIG: '{{ dlp_cache_duration_efconfig }}'
        REPLACE_ME_MALWARE_SCAN_CONFIG_CACHE_DURATION: '{{ malware_scan_config_cache_duration }}'
        REPLACE_ME_AUDIT_ZK_GOOGLE_PUBSUB_PROJECT_ID: '{{ pubsub_project_id }}'
        REPLACE_ME_AUDIT_ZK_GOOGLE_PUBSUB_APPLICATION_NAME: '{{ pubsub_application_name }}'
        REPLACE_ME_AUDIT_ZK_GOOGLE_PUBSUB_PRIVATE_KEY: '{{ pubsub_private_key }}'
        REPLACE_ME_AUDIT_ZK_GOOGLE_PUBSUB_CLIENT_EMAIL: '{{ pubsub_client_email }}'
        REPLACE_ME_FORWARDER_URL: '{{ forwarder_url }}'
        {# forced to play with replace instead of trim filter due to jinja 2.1 restriction from salt 2018 #}
        REPLACE_ME_IDM_ENV_JWT_SIGNING_KEY_JWK: '{{ idm_jwk_priv | json | replace("\\n","") | replace('"{','{') | replace('}"','}') }}'
        REPLACE_ME_IDM_ENV_JWT_PUBLIC_KEY_SET: '{{ idm_jwks | json | replace("\\n","") | replace('"{','{') | replace('}"','}') | replace('""','') }}'
        REPLACE_ME_IDM_ENV_JWT_SCOPES: '{{ idm_jwt_scopes | json | replace("\\n","") | replace('"{','{') | replace('}"','}') }}'
        REPLACE_ME_IDM_ENV_JWT_ROLE_SCOPES: '{{ idm_jwt_role_scopes | json | replace("\\n","") | replace('"{','{') | replace('}"','}') }}'
        REPLACE_ME_IDM_ENV_JWT_EXPIRATION_INTERVAL: '{{ idm_jwt_expiration_interval }}'
        {# FPT-3897 Add "pod/federationBotIds" in Salt template to update Zookeeper properties #}
        REPLACE_ME_FEDERATION_BOT_IDS: '{{ federation_bot_ids }}'
        REPLACE_ME_AUDIT_ON_TOPIC: '{{ audit_publish_on_topic }}'
        {#FPT-5344 Add audit2 values#}
        REPLACE_ME_AUDIT2_NAMESPACE: '{{ audit2_namespace }}'
        REPLACE_ME_AUDIT2_SNSSQS_AWS_ACCESS_KEY_ID: '{{ snssqs_aws_access_key_id }}'
        REPLACE_ME_AUDIT2_SNSSQS_AWS_REGION_NAME: '{{ audit2_region }}'
        REPLACE_ME_AUDIT2_SNSSQS_AWS_SECRET_KEY: '{{ snssqs_aws_secret_key }}'
        REPLACE_ME_AUDIT2_MSG_BUS_ENCRYPTION_KEY: '{{ message_bus_encryption_key }}'
        REPLACE_ME_AUDIT2_SNSSQS_MAX_NUMBER_OF_MESSAGES: '{{ snssqs_max_number_of_messages }}'
        REPLACE_ME_AUDIT2_SNSSQS_DEAD_LETTER_QUEUE_THRESHOLD: '{{ snssqs_dead_letter_queue_threshold }}'
        REPLACE_ME_AUDIT2_SNSSQS_MESSAGE_RETENTION_PERIOD: '{{ snssqs_message_retention_period }}'
        REPLACE_ME_AUDIT2_SNSSQS_RECEIVE_MESSAGE_WAIT_TIME_SECONDS: '{{ snssqs_receive_message_wait_time }}'
        REPLACE_ME_AUDIT2_SNSSQS_S3_LARGE_MESSAGE_BUCKET_NAME: '{{ snssqs_message_bucket_name }}'
        REPLACE_ME_AUDIT2_MSG_BUS_USE_ENCRYPTION: '{{ audit2_message_bus_use_encryption }}'
        REPLACE_ME_AUDIT2_SNSSQS_VISIBILITY_TIMEOUT: '{{ snssqs_visibility_timeout }}'
        REPLACE_ME_AUDIT2_SNSSQS_VISIBILITY_TIMEOUT_ON_ERROR: '{{ snssqs_visibility_timeout_on_error }}'
        
zk_config_gen2_fix_double_backslashes:
  file.replace:
    - name: {{ zk_config_file }}
    - pattern: '\\\\n'
    - repl: '\\n'

zk_config_gen2_recipe_replace_64_ES-3978:
  file.replace:
    - name: {{ zk_config_file }}
    - pattern: hazelcast-ec2.xml
    - repl: '{{ hazelcast_file_name }}'

{% if time_between_legal_acknowledgements != '604800000' %}
zk_config_gen2_recipe_special_config_timeBetweenLegalAcknowledgements:
  file.replace:
    - name: {{ zk_config_file }}
    - pattern: '"timeBetweenLegalAcknowledgements": "604800000"'
    - repl: '"timeBetweenLegalAcknowledgements": "{{ time_between_legal_acknowledgements }}"'
{% endif %}

zk_config_gen2_recipe_stopping:
  cmd.run:
    - name: "echo stopping..."

{% endif %} #} # zk_recipe_file
{% endif %} #} # zk_boot
