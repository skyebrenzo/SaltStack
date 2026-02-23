#------------------------------------------------------------------------------
# set common vars
#------------------------------------------------------------------------------
{% set hostname=grains['id'] -%}
{% set os=grains['os'] -%}
{% set ec2_region = salt['grains.get']('ec2:region') -%}

#------------------------------------------------------------------------------
# set pod region
#------------------------------------------------------------------------------
{% set pod_region = salt['pillar.get']('pod_region') -%} # command line
{% if pod_region is not defined or pod_region == '' -%}
{% set pod_region = ec2_region -%}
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
{% set user = salt['grains.get']('user', 'centos') -%}
{% set group = salt['grains.get']('group', 'centos') -%}
{% set default_user = user %}
{% set default_group = group %}

#------------------------------------------------------------------------------
# server type
#------------------------------------------------------------------------------
{% set stype = salt['grains.get']('stype', 'base') %}
{% if stype is string %}
  {% set stype_list = [stype] %}
{% elif stype is list %}
  {% set stype_list = stype %}
{% else %}
  {% set stype_list = [] %}
{% endif %}
{% set sroles = salt['grains.get']('sroles', 'base') %}

# JJP TODO: later, we may want to change domain based on env: e.g. symphonydev.com

{% set domain = 'symphony.com' -%}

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
{% set manifest = 'manifest' %}

#------------------------------------------------------------------------------
# cloud provider: gce aws vagrant
#------------------------------------------------------------------------------
{% set cloud_provider = salt['pillar.get'](pod_defaults + ':cloud_provider', 'aws') %}
{% set cloud_provider = salt['pillar.get'](pod_config + ':cloud_provider', cloud_provider) %}
{% set cloud_provider = salt['grains.get']('cloud_provider', cloud_provider) %}

#------------------------------------------------------------------------------
# POD ID
#------------------------------------------------------------------------------
{% set pod_id = salt['pillar.get'](pod_config + ':pod_id') %}
{% set pod_eid = salt['pillar.get'](pod_config + ':pod_eid') %}
{% if pod_eid is not defined or pod_eid == '' %}
{% set pod_eid = salt['pillar.get'](pod_config + ':pod_id') %}
{% endif %}

#------------------------------------------------------------------------------
# Public POD
#------------------------------------------------------------------------------
{% set public_pod = salt['pillar.get'](pod_config + ':public_pod', False) %}

#------------------------------------------------------------------------------
# set hostname format
#------------------------------------------------------------------------------
{% set hostname_format = salt['grains.get']('hostname_format') -%}
{% if hostname_format is not defined or hostname_format == '' -%}
{% set hostname_format = salt['pillar.get'](pod_config + ':' + 'hostname_format') -%}
{% endif -%}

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
# use salt files from cloud storage (e.g S3) or from _a_binaries
#------------------------------------------------------------------------------
{% set use_cloud_salt_files = salt['pillar.get'](pod_defaults + ':use_cloud_salt_files', False) %}
{% set use_cloud_salt_files = salt['pillar.get'](pod_config + ':use_cloud_salt_files', use_cloud_salt_files) %}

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

{% set topology = salt['pillar.get'](pod_config + ':topology') %}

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
{% set zk_list = salt['pillar.get'](pod_config + ':services:zookeeper', zk_list) %}
{% if zk_list is not defined %}
{% set zk_list = [hostname] %}
{% endif %}
{% set separator = '.' + domain + ',' %}
{% set zk_quorum = zk_list|join(separator) + '.' + domain + ':2181' %}
{% set separator2 = '.' + domain + ':2181,' %}
{% set zk_quorum2 = zk_list|join(separator2) + '.' + domain + ':2181' %}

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
{% set storage_key = salt['pillar.get'](pod_defaults + ':storage_encryption_key', '') %}
{% set storage_key_base64 = salt['pillar.get'](pod_defaults + ':storage_encryption_key_base64', '') %}
{% set storage_key_md5 = salt['pillar.get'](pod_defaults + ':storage_encryption_key_md5', '') %}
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
{% set java = salt['pillar.get'](pod_config + ':java', java) %}
{% set java = java|string %}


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

{% set xpod_ext_netty_pubsub_thread_count = salt['pillar.get'](pod_defaults + ':xpod:ext_netty_pubsub_thread_count', '1') %}
{% set xpod_ext_netty_pubsub_thread_count = salt['pillar.get'](pod_config + ':xpod:ext_netty_pubsub_thread_count', xpod_ext_netty_pubsub_thread_count) %}

{% set xpod_snssqs_encryption_key = salt['pillar.get'](pod_defaults + ':xpod:snssqs_encryption_key', '') %}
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

{% set pubsub_project_id = salt['pillar.get'](pod_defaults + ':pubsub:project_id', '') %}
{% set pubsub_application_name = salt['pillar.get'](pod_defaults + ':pubsub:application_name', '') %}
{% set pubsub_private_key_id = salt['pillar.get'](pod_defaults + ':pubsub:private_key_id', '') %}
{% set pubsub_private_key = salt['pillar.get'](pod_defaults + ':pubsub:private_key', '') %}
{% set pubsub_client_email = salt['pillar.get'](pod_defaults + ':pubsub:client_email', '') %}
{% set pubsub_token_uri = salt['pillar.get'](pod_defaults + ':pubsub:token_uri', '') %}
{% set pubsub_timeout_consumer = salt['pillar.get'](pod_defaults + ':pubsub:timeout_consumer', '') %}
{% set pubsub_timeout_producer = salt['pillar.get'](pod_defaults + ':pubsub:timeout_producer', '') %}
{% set pubsub_timeout_healthcheck = salt['pillar.get'](pod_defaults + ':pubsub:timeout_healthcheck', '') %}
{% set pubsub_dead_letter_queue_threshold = salt['pillar.get'](pod_defaults + ':pubsub:dead_letter_queue_threshold', '') %}
{% set pubsub_ack_deadline = salt['pillar.get'](pod_defaults + ':pubsub:ack_deadline', '') %}
{% set pubsub_error_ack_deadline = salt['pillar.get'](pod_defaults + ':pubsub:error_ack_deadline', '') %}

{% set snssqs_aws_access_key_id = salt['pillar.get'](pod_defaults + ':snssqs:aws_access_key_id', '') %}
{% set snssqs_aws_access_key_id = salt['pillar.get'](pod_config + ':snssqs:aws_access_key_id', snssqs_aws_access_key_id) %}
{% set snssqs_aws_secret_key = salt['pillar.get'](pod_defaults + ':snssqs:aws_secret_key', '') %}
{% set snssqs_aws_secret_key = salt['pillar.get'](pod_config + ':snssqs:aws_secret_key', snssqs_aws_secret_key) %}
{% set snssqs_region = salt['pillar.get'](pod_defaults + ':snssqs:region', '') %}
{% set snssqs_region = salt['pillar.get'](pod_config + ':snssqs:region', snssqs_region) %}
{% set snssqs_message_bucket_name = salt['pillar.get'](pod_defaults + ':snssqs:message_bucket_name', '') %}
{% set snssqs_message_bucket_name = salt['pillar.get'](pod_config + ':snssqs:message_bucket_name', snssqs_message_bucket_name) %}
{% set snssqs_receive_message_wait_time = salt['pillar.get'](pod_defaults + ':snssqs:receive_message_wait_time', '') %}
{% set snssqs_receive_message_wait_time = salt['pillar.get'](pod_config + ':snssqs:receive_message_wait_time', snssqs_receive_message_wait_time) %}
{% set snssqs_message_retention_period = salt['pillar.get'](pod_defaults + ':snssqs:message_retention_period', '') %}
{% set snssqs_message_retention_period = salt['pillar.get'](pod_config + ':snssqs:message_retention_period', snssqs_message_retention_period) %}
{% set snssqs_visibility_timeout = salt['pillar.get'](pod_defaults + ':snssqs:visibility_timeout', '') %}
{% set snssqs_visibility_timeout = salt['pillar.get'](pod_config + ':snssqs:visibility_timeout', snssqs_visibility_timeout) %}
{% set snssqs_visibility_timeout_on_error = salt['pillar.get'](pod_defaults + ':snssqs:visibility_timeout_on_error', '') %}
{% set snssqs_visibility_timeout_on_error = salt['pillar.get'](pod_config + ':snssqs:visibility_timeout_on_error', snssqs_visibility_timeout_on_error) %}
{% set snssqs_max_number_of_messages = salt['pillar.get'](pod_defaults + ':snssqs:max_number_of_messages', '') %}
{% set snssqs_max_number_of_messages = salt['pillar.get'](pod_config + ':snssqs:max_number_of_messages', snssqs_max_number_of_messages) %}
{% set snssqs_dead_letter_queue_threshold = salt['pillar.get'](pod_defaults + ':snssqs:dead_letter_queue_threshold', '') %}
{% set snssqs_dead_letter_queue_threshold = salt['pillar.get'](pod_config + ':snssqs:dead_letter_queue_threshold', snssqs_dead_letter_queue_threshold) %}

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
{% set dlp_cache_duration_efpolicy = salt['pillar.get'](pod_defaults + ':dlp_cache_duration_efpolicy', 60000) %}
{% set dlp_cache_duration_efpolicy = salt['pillar.get'](pod_config + ':dlp_cache_duration_efpolicy', dlp_cache_duration_efpolicy) %}
{% set dlp_cache_duration_efwhitelist = salt['pillar.get'](pod_defaults + ':dlp_cache_duration_efwhitelist', 60000) %}
{% set dlp_cache_duration_efwhitelist = salt['pillar.get'](pod_config + ':dlp_cache_duration_efwhitelist', dlp_cache_duration_efwhitelist) %}
{% set dlp_cache_duration_efconfig = salt['pillar.get'](pod_defaults + ':dlp_cache_duration_efconfig', 60000) %}
{% set dlp_cache_duration_efconfig = salt['pillar.get'](pod_config + ':dlp_cache_duration_efconfig', dlp_cache_duration_efconfig) %}

{% set malware_scan_config_cache_duration = salt['pillar.get'](pod_defaults + ':malware_scan_config_cache_duration', 60000) %}
{% set malware_scan_config_cache_duration = salt['pillar.get'](pod_config + ':malware_scan_config_cache_duration', malware_scan_config_cache_duration) %}


{% set max_room_size = salt['pillar.get'](pod_defaults + ':max_room_size', '1000') %}
{% set max_room_size = salt['pillar.get'](pod_config + ':max_room_size', max_room_size) %}

# Forwarder URL

{% if env == 'dev' -%}
    {% set forwarder_url = 'https://'+pod_eid|string+'-s2fwd.d.isym.io' -%}
{% else -%}
    {% set forwarder_url = 'https://'+pod_eid|string+'-s2fwd.q.isym.io' -%}
{% endif -%}

# The following variable verifies if the interface name used is eth0
{% set eth_interface = salt['grains.has_value']('ip_interfaces:eth0') %}

# Get grafana token from pillars
{% set grafana_token = salt['pillar.get'](pod_defaults + ':monitoring:grafana_token:', '') %}
{% set grafana_token = salt['pillar.get'](pod_config + ':monitoring:grafana_token:', grafana_token) %}

# Get pod data nitro type for pod migration
{% set data_nitro = salt['grains.get']('data_nitro', False) %}

{# FPT-5294 Add "publishAuditOnTopic" in Salt template to update Zookeeper properties #}
{% set audit_publish_on_topic = salt['pillar.get'](pod_defaults + ':audit_publish_on_topic', 'false') %}
{% set audit_publish_on_topic = salt['pillar.get'](pod_config   + ':audit_publish_on_topic', audit_publish_on_topic) %}

{# FPT-5344 Set configuration values for REPLACE_ME_AUDIT2_XXX #}
{% set pod_region = salt['pillar.get'](pod_config   + ':region', 'us-east-1') %}
{% set audit_region= {
   'us-east-1' : "us-east-1",
   'us-east1' : "us-east-1",
   'us-east-2' : "us-east-1",
   'us-west-1' : "us-east-1",
   'us-west1' : "us-east-1",
   'us-west-2' : "us-east-1",
   'us-west2' : "us-east-1",
   'us-central1' : "us-east-1",
   'northamerica-northeast1' : "us-east-1",
   'us-gov-west-1' : "us-east-1",
   'ca-central-1' : "us-east-1",
   'sa-east-1' : "us-east-1",
   'southamerica-east1' : "us-east-1",
   'eu-west-1' : "eu-west-1",
   'europe-west1' : "eu-west-1",
   'eu-west-2' : "eu-west-1",
   'eu-west-3': "eu-west-1",
   'eu-central-1' : "eu-west-1",
   'europe-north1' : "eu-west-1",
   'ap-southeast-1' : "ap-southeast-1",
   'ap-southeast-2' : "ap-southeast-1",
   'ap-south-1' : "ap-southeast-1",
   'ap-northeast-1' : "ap-southeast-1",
   'ap-northeast-2' : "ap-southeast-1",
   'australia-southeast1' : "ap-southeast-1",
   'cn-north-1' : "ap-southeast-1",
   'asia-east1' : "ap-southeast-1",
   'asia-southeast1' : "ap-southeast-1",
   'asia-northeast1' : "ap-southeast-1"
}
%}
{% set audit2_region = audit_region[pod_region] %}
{% set audit2_namespace = env + '-' + audit2_region %}
{% set audit2_namespace = salt['pillar.get'](pod_config   + ':audit2:message_bus:namespace', audit2_namespace) %}
{% set audit2_message_bus_use_encryption = salt['pillar.get'](pod_defaults + ':audit2:message_bus:use_encryption', False) %}
{% set audit2_message_bus_use_encryption = salt['pillar.get'](pod_config + ':audit2:message_bus:use_encryption', audit2_message_bus_use_encryption) %}

{# SRE-8412 Set configuration values for restarting DB services #}
{% set db_cert_upgrade = salt['pillar.get'](pod_defaults + ':symphony_pki:db_cert_upgrade', False) %}
{% set db_cert_upgrade = salt['pillar.get'](pod_config + ':symphony_pki:db_cert_upgrade', db_cert_upgrade) %}
