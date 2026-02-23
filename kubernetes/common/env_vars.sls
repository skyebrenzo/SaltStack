#------------------------------------------------------------------------------
# set common vars
#------------------------------------------------------------------------------
{% set os=grains['os'] -%}
{% set ec2_region = salt['grains.get']('ec2:region') -%}

#------------------------------------------------------------------------------
# set pod region
#------------------------------------------------------------------------------
{% set pod_region = salt['pillar.get']('pod_region') -%} # command line
{% if pod_region is not defined or pod_region == '' -%}
{% set pod_region = salt['grains.get']('pod_region') -%}
{% endif -%}
{% if pod_region is not defined or pod_region == '' -%}
{% set pod_region = salt['grains.get']('ec2:region') -%}
{% endif -%}

{% set short_region = salt['pillar.get']('aws_info:regions:' + pod_region + ':short_name', '') -%}

#------------------------------------------------------------------------------
# set env
#------------------------------------------------------------------------------
{% set env = salt['pillar.get']('env') -%} # command line
{% if env is not defined or env == '' -%}
{% set env = salt['grains.get']('env', 'dev') -%}
{% endif %}

#------------------------------------------------------------------------------
# set user
#------------------------------------------------------------------------------
{% set user = salt['grains.get']('user', 'root') -%}
{% set group = salt['grains.get']('group', 'root') -%}
{% set default_user = user %}
{% set default_group = group %}

#------------------------------------------------------------------------------
# server type
#------------------------------------------------------------------------------
{% set stype = salt['grains.get']('stype', 'base') %}
{% set sroles = salt['grains.get']('sroles', 'base') %}


{% set domain = salt['grains.get']('domain', 'symphony.com') %}
{% if domain %}
{% set domain = '.' + domain %}
{% else %}
{% set domain = '' %}
{% endif %}

# -----------------------------------------------------------------------------
# DF2 configuration
# -----------------------------------------------------------------------------
{% set is_df2_enabled = salt['grains.get']('is_df2_enabled', false) %}

#------------------------------------------------------------------------------
# POD naming conventions
#------------------------------------------------------------------------------
#
# <pshort>-<pgroup>-<penv>-<ptype>-<plregion>-<pinstance>
#
{% set client_short = salt['grains.get']('client_short', '') %}
{% set client_group = salt['grains.get']('client_group', 'na') %}

{% set pod_short = salt['grains.get']('pod_short', client_short) %}
{% set pod_group = salt['grains.get']('pod_group', client_group) %}
{% set pod_type = salt['grains.get']('pod_type', 'chat') %}
{% set pod_logical_region = salt['grains.get']('pod_logical_region', 'glb') %}
{% set pod_instance = salt['grains.get']('pod_instance', '1') %}
{% set pod_instance = pod_instance|string %}
{% set pod_env = salt['grains.get']('pod_env', env) %}

{% set pod_name = salt['grains.get']('pod_name', '') %}
{% if pod_name is not defined or pod_name == '' %}
{% set pod_name = pod_short + '-' + pod_group + '-' + pod_env + '-' +
                  pod_type + '-' + pod_logical_region + '-' + pod_instance %}
{% endif %}

#------------------------------------------------------------------------------
# set obsolete "pod"
#------------------------------------------------------------------------------
{% set old_pod = salt['pillar.get']('pod', '') -%} # command line
{% if old_pod is not defined or old_pod == '' -%}
{% set old_pod = salt['grains.get']('pod', '') -%}
{% endif -%}
{% if old_pod is not defined or old_pod == '' -%}
{% if env == 'dev' or env == 'qa' -%}
{% set old_pod = client_group -%}
{% else -%}
  {% if client_short == 'sym' -%}
    {% set old_pod = client_group -%}
  {% else -%}
    {% set old_pod = client_short -%}
  {% endif -%}
{% endif -%}
{% endif -%}

#------------------------------------------------------------------------------
# POD config
#------------------------------------------------------------------------------
{% set pod_defaults = 'pod_defaults' %}
{% set pod_config = pod_name %}

#------------------------------------------------------------------------------
# cloud provider: gce aws vagrant
#------------------------------------------------------------------------------
{% set cloud_provider = salt['pillar.get'](pod_defaults + ':cloud_provider', 'aws') %}
{% set cloud_provider = salt['pillar.get'](pod_config + ':cloud_provider', cloud_provider) %}
{% set cloud_provider = salt['grains.get']('cloud_provider', cloud_provider) %}

#------------------------------------------------------------------------------
# POD ID
#------------------------------------------------------------------------------
{% set pod_id = salt['grains.get']('pod_id', '1') %}
{% set pod_eid = salt['grains.get']('pod_eid', pod_id) %}
{% if pod_eid == None -%}
{% set pod_eid = pod_id -%}
{% endif -%}

{% set dir_mocked = salt['grains.get']('dir_mocked', True) %}

#------------------------------------------------------------------------------
# Public POD
#------------------------------------------------------------------------------
{% set public_pod = salt['grains.get']('public_pod', '') %}
{% if public_pod != True -%}
{% set public_pod = False -%}
{% endif -%}

#------------------------------------------------------------------------------
# hostname
#------------------------------------------------------------------------------
{% set hostname = salt['grains.get']('hostname', '') %}

#------------------------------------------------------------------------------
# set dns forwarders
#------------------------------------------------------------------------------
{% set gce_default_dns_forwarders = ['169.254.169.254'] %}
{% set dns_forwarders = salt['pillar.get'](pod_defaults + ':dns_forwarders', gce_default_dns_forwarders) %}
{% set dns_forwarders = salt['pillar.get'](pod_config + ':dns_forwarders', dns_forwarders) %}
{% set dns_forwarders = salt['grains.get']('dns_forwarders', dns_forwarders) %}

#------------------------------------------------------------------------------
# pdns slaves
#------------------------------------------------------------------------------
{% set pdns_slaves = salt['grains.get']('pdns_slaves') -%}
{% if pdns_slaves is not defined or pdns_slaves == '' -%}
{% set pdns_slaves = salt['pillar.get'](pod_config + ':' + 'pdns_slaves') -%}
{% endif -%}
{% if pdns_slaves is not defined or pdns_slaves == '' -%}
{% set pdns_slaves = salt['pillar.get'](pod_defaults + ':' + 'pdns_slaves', 4) -%}
{% endif -%}

#------------------------------------------------------------------------------
# pdns mysql password
#------------------------------------------------------------------------------
{% set pdns_sql_passwd = salt['grains.get']('pdns_sql_passwd') -%}
{% if pdns_sql_passwd is not defined or pdns_sql_passwd == '' -%}
{% set pdns_sql_passwd = salt['pillar.get'](pod_config + ':' + 'pdns_sql_passwd') -%}
{% endif -%}
{% if pdns_sql_passwd is not defined or pdns_sql_passwd == '' -%}
{% set pdns_sql_passwd = salt['pillar.get'](pod_defaults + ':' + 'pdns_sql_passwd', 4) -%}
{% endif -%}

#------------------------------------------------------------------------------
# pdns API password
#------------------------------------------------------------------------------
{% set pdns_api_passwd = salt['grains.get']('pdns_api_passwd') -%}
{% if pdns_api_passwd is not defined or pdns_api_passwd == '' -%}
{% set pdns_api_passwd = salt['pillar.get'](pod_config + ':' + 'pdns_api_passwd') -%}
{% endif -%}
{% if pdns_api_passwd is not defined or pdns_api_passwd == '' -%}
{% set pdns_api_passwd = salt['pillar.get'](pod_defaults + ':' + 'pdns_api_passwd', 4) -%}
{% endif -%}

#------------------------------------------------------------------------------
# pdns master
#------------------------------------------------------------------------------
{% set pdns_master = salt['grains.get']('pdns_master') -%}
{% if pdns_master is not defined or pdns_master == '' -%}
{% set pdns_master = salt['pillar.get'](pod_config + ':' + 'pdns_master') -%}
{% endif -%}
{% if pdns_master is not defined or pdns_master == '' -%}
{% set pdns_master = salt['pillar.get'](pod_defaults + ':' + 'pdns_master', 4) -%}
{% endif -%}

#------------------------------------------------------------------------------
# pdns aws account
#------------------------------------------------------------------------------
{% set pdns_aws_account = salt['grains.get']('pdns_aws_account') -%}
{% if pdns_aws_account is not defined or pdns_aws_account == '' -%}
{% set pdns_aws_account = salt['pillar.get'](pod_config + ':' + 'pdns_aws_account') -%}
{% endif -%}
{% if pdns_aws_account is not defined or pdns_aws_account == '' -%}
{% set pdns_aws_account = salt['pillar.get'](pod_defaults + ':' + 'pdns_aws_account', 4) -%}
{% endif -%}

#------------------------------------------------------------------------------
# pdns aws secret
#------------------------------------------------------------------------------
{% set pdns_aws_secret = salt['grains.get']('pdns_aws_secret') -%}
{% if pdns_aws_secret is not defined or pdns_aws_secret == '' -%}
{% set pdns_aws_secret = salt['pillar.get'](pod_config + ':' + 'pdns_aws_secret') -%}
{% endif -%}
{% if pdns_aws_secret is not defined or pdns_aws_secret == '' -%}
{% set pdns_aws_secret = salt['pillar.get'](pod_defaults + ':' + 'pdns_aws_secret', 4) -%}
{% endif -%}

#------------------------------------------------------------------------------
# symphony es dns-sync script version
#------------------------------------------------------------------------------
{% set pdns_sync_vers = salt['grains.get']('pdns_sync_vers') -%}
{% if pdns_sync_vers is not defined or pdns_sync_vers == '' -%}
{% set pdns_sync_vers = salt['pillar.get'](pod_config + ':' + 'pdns_sync_vers') -%}
{% endif -%}
{% if pdns_sync_vers is not defined or pdns_sync_vers == '' -%}
{% set pdns_sync_vers = salt['pillar.get'](pod_defaults + ':' + 'pdns_sync_vers', 4) -%}
{% endif -%}

#------------------------------------------------------------------------------
# set hostname prefix
#------------------------------------------------------------------------------
{% set hostname_vers = salt['grains.get']('hostname_vers') -%}
{% if hostname_vers is not defined or hostname_vers == '' -%}
{% set hostname_vers = salt['pillar.get'](pod_config + ':' + 'hostname_vers') -%}
{% endif -%}
{% if hostname_vers is not defined or hostname_vers == '' -%}
{% set hostname_vers = salt['pillar.get'](pod_defaults + ':' + 'hostname_vers', 4) -%}
{% endif -%}

{% if hostname_format is defined and hostname_format == 'orig' -%}
{% set hostname_prefix = old_pod -%}
{% elif hostname_vers == 3 -%}
{% set hostname_prefix = old_pod + '-' + env + '-' + short_region -%}
{% else -%}
{% set hostname_prefix = client_short + '-' + client_group + '-' + env + '-' + short_region -%}
{% endif -%}

#------------------------------------------------------------------------------
# set salt data dir (e.g. top dir of _a_binaries)
#------------------------------------------------------------------------------
{% set salt_data_dir = salt['pillar.get']('salt_data_dir') -%} # command line
{% if salt_data_dir is not defined or salt_data_dir == '' -%}
{% set salt_data_dir = salt['pillar.get'](pod_defaults + ':' + 'salt_data_dir') -%}
{% endif -%}
{% if salt_data_dir is not defined or salt_data_dir == '' -%}
{% set salt_data_dir = '/srv/salt/prod' -%}
{% endif -%}

#------------------------------------------------------------------------------
# allinone
#------------------------------------------------------------------------------
{% set allinone = salt['grains.get']('allinone') %}
{% if allinone is not defined or allinone == '' %}
{% set allinone = salt['pillar.get'](pod_config + ':allinone') %}
{% endif %}
{% if allinone is not defined or allinone == '' %}
{% set allinone = salt['pillar.get'](pod_defaults + ':allinone', False) %}
{% endif %}

{% set allinone_ha = salt['grains.get']('allinone_ha') %}
{% if allinone_ha is not defined or allinone_ha == '' %}
{% set allinone_ha = salt['pillar.get'](pod_config + ':allinone_ha') %}
{% endif %}
{% if allinone_ha is not defined or allinone_ha == '' %}
{% set allinone_ha = salt['pillar.get'](pod_defaults + ':allinone_ha', False) %}
{% endif %}

#------------------------------------------------------------------------------
# kubernetes
#------------------------------------------------------------------------------
{% set kubernetes = salt['grains.get']('kubernetes') %}
{% if kubernetes is not defined or kubernetes == '' %}
{% set kubernetes = salt['pillar.get'](pod_config + ':kubernetes') %}
{% endif %}
{% if kubernetes is not defined or kubernetes == '' %}
{% set kubernetes = salt['pillar.get'](pod_defaults + ':kubernetes', False) %}
{% endif %}

#------------------------------------------------------------------------------
# zookeepers (old)
#------------------------------------------------------------------------------
{% if hostname_format is defined and hostname_format == 'orig' %} #{
   {% set zk1 = client_short + '-zookeeper1.symphony.com' %}
   {% set zk2 = client_short + '-zookeeper2.symphony.com' %}
   {% set zk3 = client_short + '-zookeeper3.symphony.com' %}
{% elif old_pod %}
   {% set zk1 = old_pod + '-zookeeper1.symphony.com' %}
   {% set zk2 = old_pod + '-zookeeper2.symphony.com' %}
   {% set zk3 = old_pod + '-zookeeper3.symphony.com' %}
{% else %}
   {% set zk1 = 'zk1.symphony.com' %}
   {% set zk2 = 'zk2.symphony.com' %}
   {% set zk3 = 'zk3.symphony.com' %}
{% endif %} #}

#------------------------------------------------------------------------------
# zookeepers
#------------------------------------------------------------------------------
{% set zk_list = salt['grains.get']('zookeepers', '') %}
{% set separator = domain + ',' %}
{% set separator2 = domain + ':2181,' %}
{% set zk_quorum = zk_list|join(separator) + ':2181' %}
{% set zk_quorum2 = zk_list|join(separator2) + ':2181' %}

#------------------------------------------------------------------------------
# artifactory / repo
#------------------------------------------------------------------------------
{% set repo_user = salt['pillar.get'](pod_defaults + ':repo_user', 'services') %}
{% set repo_user = salt['pillar.get'](pod_config + ':repo_user', repo_user) %}

{% set repo_pw = salt['pillar.get'](pod_defaults + ':repo_pw', 'Services123456') %}
{% set repo_pw = salt['pillar.get'](pod_config + ':repo_pw', repo_pw) %}

{% set repo_base_url = 'https://' + repo_user + ':' + repo_pw + '@' + 'repo.symphony.com' %}
{% set repo_base_url = salt['pillar.get'](pod_defaults + ':repo_base_url', repo_base_url) %}
{% set repo_base_url = salt['pillar.get'](pod_config + ':repo_base_url', repo_base_url) %}

#------------------------------------------------------------------------------
# backend and frontend versions
#------------------------------------------------------------------------------
{% set sym_sbe = salt['grains.get']('sym_sbe', '') %}
{% set sym_sfe_login = salt['grains.get']('sym_sfe_login', '') %}
{% set sym_sfe_client = salt['grains.get']('sym_sfe_client', '') %}
{% set sym_sfe_admin = salt['grains.get']('sym_sfe_admin', '') %}

#------------------------------------------------------------------------------
# Symphony Version
#------------------------------------------------------------------------------
{% set sym_vers_major = salt['pillar.get'](pod_config + ':vers_major')|string %}
{% set sym_vers_minor = salt['pillar.get'](pod_config + ':vers_minor')|string %}
{% set sym_vers_patch = salt['pillar.get'](pod_config + ':vers_patch')|string %}

{% if sym_vers_major is not defined or sym_vers_major == '' %}
{% set sym_vers_major = salt['pillar.get'](pod_defaults + ':vers_major')|string %}
{% endif %}

{% if sym_vers_minor is not defined or sym_vers_minor == '' %}
{% set sym_vers_minor = salt['pillar.get'](pod_defaults + ':vers_minor')|string %}
{% endif %}

{% if sym_vers_patch is not defined or sym_vers_patch == '' %}
{% set sym_vers_patch = salt['pillar.get'](pod_defaults + ':vers_patch')|string %}
{% endif %}

{% if sym_vers_major is defined and sym_vers_minor is defined and sym_vers_patch is defined and
      sym_vers_major != '' and sym_vers_minor != '' and sym_vers_patch != '' %}
{% set sym_vers = sym_vers_major + '-' + sym_vers_minor + '-' + sym_vers_patch %}
{% set sym_chat_vers = sym_vers_major + '-' + sym_vers_minor + '-' + sym_vers_patch %}
{% set symphony_vers = sym_vers_major + '-' + sym_vers_minor + '-' + sym_vers_patch %}
{% else %}
{% set sym_vers = '' %}
{% set sym_chat_vers = '' %}
{% set symphony_vers = '' %}
{% endif %}

#------------------------------------------------------------------------------
# Email configuration. Options: aws, sendgrid. Default for AWS: aws. Default for Google: sendgrid.
# Pillar configuration will override defaults, only if it is a valid option.
#------------------------------------------------------------------------------
{% set email_cloud_provider = 'aws' %}
{% set email_cloud_provider_from_pillar = salt['pillar.get'](pod_defaults + ':email_cloud_provider', '') %}
{% set email_cloud_provider_from_pillar = salt['pillar.get'](pod_config + ':email_cloud_provider', email_cloud_provider_from_pillar) %}
{% if email_cloud_provider_from_pillar in ['aws', 'sendgrid'] %}
  {% set email_cloud_provider = email_cloud_provider_from_pillar %}
{% elif cloud_provider == 'gce' %}
  {% set email_cloud_provider = 'sendgrid' %}
{% endif %}

#------------------------------------------------------------------------------
# File storage configuration.
# Options: aws, gce & simulator.
# Default for AWS: aws. Default for Google: gce.
# Default for env hyperdrive or deathstar and cloud_provider == vagrant: simulator.
# Pod_defaults & pod Pillar configuration will override defaults, only if it is a valid option.
#------------------------------------------------------------------------------
{% set storage_cloud_provider = cloud_provider %}
{% set storage_cloud_provider_from_pillar = salt['pillar.get'](pod_defaults + ':storage_cloud_provider', '') %}
{% set storage_cloud_provider_from_pillar = salt['pillar.get'](pod_config + ':storage_cloud_provider', storage_cloud_provider_from_pillar) %}
{% if storage_cloud_provider_from_pillar in ['aws','gce','simulator'] %}
  {% set storage_cloud_provider = storage_cloud_provider_from_pillar %}
{% elif env in ['deathstar', 'hyperdrive'] or cloud_provider == 'vagrant' %}
  {% set storage_cloud_provider = 'simulator' %}
{% endif %}

#------------------------------------------------------------------------------
# Hazelcast configuration.
# Options: aws, gce & local.
# Default for AWS: aws. Default for Google: gce.
# Default for env hyperdrive or deathstar and cloud_provider == vagrant: local.
# Pod_defaults & pod Pillar configuration CANNOT override defaults as the pod will not start.
#------------------------------------------------------------------------------
{% set hazelcast_cloud_provider = cloud_provider %}
{% if env in ['deathstar', 'hyperdrive'] or cloud_provider == 'vagrant' %}
  {% set hazelcast_cloud_provider = 'local' %}
{% endif %}

#------------------------------------------------------------------------------
# Java Configuration
#   - pillar flag to enable installation of Java 1.8 using "java: '1.8'"
#   - otherwise, we default to Java 1.7
#------------------------------------------------------------------------------
{% set java = salt['pillar.get'](pod_defaults + ':java', '1.7') %}
{% set java = salt['pillar.get'](pod_config + ':java') %}
{% set java = java|string %}

#------------------------------------------------------------------------------
# xpod server
#------------------------------------------------------------------------------
{% set xpod_port = salt['grains.get']('xpod_port', '8992') %}
{% set xpod_servers = salt['grains.get']('xpod_servers', '') %}

#------------------------------------------------------------------------------
# Message Bus configuration
#   - Options: kafka (default), google
#   - See CP-990 for more details
#------------------------------------------------------------------------------
{% set message_bus_provider = salt['pillar.get'](pod_defaults + ':message_bus:provider', 'kafka') %}
{% set message_bus_provider = salt['pillar.get'](pod_config + ':message_bus:provider', message_bus_provider) %}
{% set xpod_message_bus_provider = salt['pillar.get'](pod_defaults + ':xpod:message_bus_provider', 'snssqs') %}
{% set xpod_message_bus_impl_class = salt['pillar.get'](pod_defaults + ':xpod:xpod_message_bus_impl_class', 'com.symphony.messaging.impl.aws.snssqs.SNSSQSBroker') %}

{% set message_bus_use_encryption = salt['pillar.get'](pod_defaults + ':message_bus:use_encryption', False) %}
{% set message_bus_use_encryption = salt['pillar.get'](pod_config + ':message_bus:use_encryption', message_bus_use_encryption) %}

{% set message_bus_encryption_key = salt['pillar.get'](pod_defaults + ':message_bus:encryption_key', '') %}
{% set message_bus_encryption_key = salt['pillar.get'](pod_config + ':message_bus:encryption_key', message_bus_encryption_key) %}

{% set xpod_snssqs_region = salt['pillar.get'](pod_defaults + ':xpod:aws_region_name', 'us-east-1') %}
{% set xpod_snssqs_region = salt['pillar.get'](pod_config + ':xpod:aws_region_name', xpod_snssqs_region) %}

{% set xpod_snssqs_encryption_key = salt['pillar.get'](pod_defaults + ':xpod:snssqs_encryption_key', 'MAXLlXIKHg/jl7Ixnu85VjkQT9wCsv1gBd06vJri9J0=') %}
{% set xpod_snssqs_visibility_timeout = salt['pillar.get'](pod_defaults + ':xpod:snssqs_visibility_timeout', '10') %}
{% set xpod_snssqs_visibility_timeout_on_error = salt['pillar.get'](pod_defaults + ':xpod:snssqs_visibility_timeout_on_error', '60') %}

{% set message_bus_namespace = salt['pillar.get'](pod_defaults + ':message_bus:namespace', pod_name) %}
{% set message_bus_namespace = salt['pillar.get'](pod_config + ':message_bus:namespace', message_bus_namespace) %}

{% set message_bus_impl_class = salt['pillar.get'](pod_defaults + ':message_bus:impl_class', 'com.symphony.messaging.impl.kafka.Kafka08Broker') %}
{% set message_bus_impl_class = salt['pillar.get'](pod_config + ':message_bus:impl_class', message_bus_impl_class) %}
{% if message_bus_provider == 'google' %}
  {% set message_bus_impl_class = salt['pillar.get'](pod_defaults + ':pubsub:impl_class', 'com.symphony.messaging.impl.googlepubsub.GoogleMessageBroker') %}
{% endif %}
{% if message_bus_provider == 'snssqs' %}
  {% set message_bus_impl_class = salt['pillar.get'](pod_defaults + ':snssqs:impl_class', 'com.symphony.messaging.impl.aws.snssqs.SNSSQSBroker') %}
{% endif %}

{% set pubsub_audit_project_id = salt['pillar.get'](pod_defaults + ':pubsub:audit_project_id', '') %}
{% set pubsub_audit_application_name = salt['pillar.get'](pod_defaults + ':pubsub:audit_application_name', '') %}
{% set pubsub_audit_private_key = salt['pillar.get'](pod_defaults + ':pubsub:audit_private_key', '') %}
{% set pubsub_audit_client_email = salt['pillar.get'](pod_defaults + ':pubsub:audit_client_email', '') %}

{% set pubsub_project_id = salt['pillar.get'](pod_defaults + ':pubsub:project_id', '') %}
{% set pubsub_application_name = salt['pillar.get'](pod_defaults + ':pubsub:application_name', '') %}
{% set pubsub_private_key_id = salt['pillar.get'](pod_defaults + ':pubsub:private_key_id', '') %}
{% set pubsub_private_key = salt['pillar.get'](pod_defaults + ':pubsub:private_key', '') %}
{# Escape the "\n" special characters in the private key. #}
{% set pubsub_private_key = pubsub_private_key.replace("\\n", "\\\\n") %}
{% set pubsub_client_email = salt['pillar.get'](pod_defaults + ':pubsub:client_email', '') %}
{% set pubsub_token_uri = salt['pillar.get'](pod_defaults + ':pubsub:token_uri', '') %}
{% set pubsub_timeout_consumer = salt['pillar.get'](pod_defaults + ':pubsub:timeout_consumer', '') %}
{% set pubsub_timeout_producer = salt['pillar.get'](pod_defaults + ':pubsub:timeout_producer', '') %}
{% set pubsub_timeout_healthcheck = salt['pillar.get'](pod_defaults + ':pubsub:timeout_healthcheck', '') %}
{% set pubsub_dead_letter_queue_threshold = salt['pillar.get'](pod_defaults + ':pubsub:dead_letter_queue_threshold', '') %}
{% set pubsub_ack_deadline = salt['pillar.get'](pod_defaults + ':pubsub:ack_deadline', '') %}
{% set pubsub_error_ack_deadline = salt['pillar.get'](pod_defaults + ':pubsub:error_ack_deadline', '') %}

{% if is_df2_enabled == true and pod_env == 'qa' %}
  {% set df2_aws_env = 'qa_' %}
  {% set bucket_name = 'mt-sqs-qa-ause1' %}
{% else %}
  {% set df2_aws_env = '' %}
  {% set bucket_name = salt['pillar.get'](pod_defaults + ':snssqs:message_bucket_name', '') %}
{% endif %}

{% set snssqs_aws_access_key_id = salt['pillar.get'](pod_defaults + ':snssqs:' + df2_aws_env + 'aws_access_key_id', '') %}
{% set snssqs_aws_secret_key = salt['pillar.get'](pod_defaults + ':snssqs:' + df2_aws_env + 'aws_secret_key', '') %}
{% set snssqs_region = salt['pillar.get'](pod_defaults + ':snssqs:region', '') %}
{% set snssqs_message_bucket_name = bucket_name %}
{% set snssqs_receive_message_wait_time = salt['pillar.get'](pod_defaults + ':snssqs:receive_message_wait_time', '') %}
{% set snssqs_message_retention_period = salt['pillar.get'](pod_defaults + ':snssqs:message_retention_period', '') %}
{% set snssqs_visibility_timeout = salt['pillar.get'](pod_defaults + ':snssqs:visibility_timeout', '') %}
{% set snssqs_visibility_timeout_on_error = salt['pillar.get'](pod_defaults + ':snssqs:visibility_timeout_on_error', '') %}
{% set snssqs_max_number_of_messages = salt['pillar.get'](pod_defaults + ':snssqs:max_number_of_messages', '') %}
{% set snssqs_dead_letter_queue_threshold = salt['pillar.get'](pod_defaults + ':snssqs:dead_letter_queue_threshold', '') %}

#------------------------------------------------------------------------------
# Persistence configuration
#   - Options: hbase (default), gce (BigTable)
#   - See CP-1229 for more details
#------------------------------------------------------------------------------
{% set dao_storage = salt['pillar.get'](pod_defaults + ':dao_storage', 'hbase') %}
{% set dao_storage = salt['pillar.get'](pod_config + ':dao_storage', dao_storage) %}

# -----------------------------------------------------------------------------
# DLP configuration
# -----------------------------------------------------------------------------
{% set dlp_symproxy_timeout = salt['pillar.get'](pod_defaults + ':dlp_symproxy_timeout', 5000) %}
{% set dlp_symproxy_timeout = salt['pillar.get'](pod_config + ':dlp_symproxy_timeout', dlp_symproxy_timeout) %}
{% set dlp_symproxy_1mb_timeout = salt['pillar.get'](pod_defaults + ':dlp_symproxy_1mb_timeout', 15000) %}
{% set dlp_symproxy_1mb_timeout = salt['pillar.get'](pod_config + ':dlp_symproxy_1mb_timeout', dlp_symproxy_1mb_timeout) %}
{% set dlp_symproxy_5mb_timeout = salt['pillar.get'](pod_defaults + ':dlp_symproxy_5mb_timeout', 30000) %}
{% set dlp_symproxy_5mb_timeout = salt['pillar.get'](pod_config + ':dlp_symproxy_5mb_timeout', dlp_symproxy_5mb_timeout) %}
{% set dlp_symproxy_more_than_5mb_timeout = salt['pillar.get'](pod_defaults + ':dlp_symproxy_more_than_5mb_timeout', 60000) %}
{% set dlp_symproxy_more_than_5mb_timeout = salt['pillar.get'](pod_config + ':dlp_symproxy_more_than_5mb_timeout', dlp_symproxy_more_than_5mb_timeout) %}
{% set dlp_cache_duration_efpolicy = salt['pillar.get'](pod_defaults + ':dlp_cache_duration_efpolicy', 2000) %}
{% set dlp_cache_duration_efpolicy = salt['pillar.get'](pod_config + ':dlp_cache_duration_efpolicy', dlp_cache_duration_efpolicy) %}
{% set dlp_cache_duration_efwhitelist = salt['pillar.get'](pod_defaults + ':dlp_cache_duration_efwhitelist', 2000) %}
{% set dlp_cache_duration_efwhitelist = salt['pillar.get'](pod_config + ':dlp_cache_duration_efwhitelist', dlp_cache_duration_efwhitelist) %}
{% set dlp_cache_duration_efconfig = salt['pillar.get'](pod_defaults + ':dlp_cache_duration_efconfig', 2000) %}
{% set dlp_cache_duration_efconfig = salt['pillar.get'](pod_config + ':dlp_cache_duration_efconfig', dlp_cache_duration_efconfig) %}

{% set malware_scan_config_cache_duration = salt['pillar.get'](pod_defaults + ':malware_scan_config_cache_duration', 2000) %}
{% set malware_scan_config_cache_duration = salt['pillar.get'](pod_config + ':malware_scan_config_cache_duration', malware_scan_config_cache_duration) %}

# -----------------------------------------------------------------------------
# RTC configuration
# -----------------------------------------------------------------------------
{% set webrtc_signaling_appid = 'rtc-signaling-qa' %}
{% set webrtc_keystore_name = '/data/utils/certs/webrtc.keystore' %}

# Tenant Id and Forwarder URL
{% set forwarder_url = salt['pillar.get'](pod_config +':forwarder_url', '') %}
