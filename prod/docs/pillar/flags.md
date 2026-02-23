<h1>Flags Definition</h1>

<h2>access_keys</h2>
AWS IAM access keys used to generate Zookeeper configs

<h2>addons_enabled_regex</h2>
YAML list of enabled SFE JSON bundle files - should be in regex format used by SED

<h2>addons_regex</h2>
YAML list of all SFE JSON bundle files - should be in regex format used by SED

<h2>admin_company_id</h2>
Company ID used by Mongo bootstrap

<h2>admin_email</h2>
Admin Email used by Mongo bootstrap

<h2>admin_pw</h2>
Admin Password used by Mongo bootstrap

<h2>admin_users</h2>
List of admin users used by Zookeeper config - see maestro:admin.users key

<h2>all_nodes</h2>
List of all Nodes in a POD - used by the salt-cloud generator (e.g. pod.create state) to build the "global" POD map

<h2>allinone</h2>
Used in various states to test for an "All-In-One" node architecture (e.g. entire Symphony stack runs on one node)

<h2>allowed_domains</h2>
Used in tomcat.config to set the allowed request origin domains (e.g. "-Daccess.control.allow.origin") NOTE: see also: "enable_allowed_domains"

<h2>app_metrics</h2>
Used in Zookeeper config to set REPLACE_ME_APP_METRICS_ACTIVE_LEVEL

<h2>avatars_access_key</h2>
AWS IAM access key to global Avatar S3 bucket used to generate Zookeeper config - usually set in pod_defaults.sls

<h2>avatars_secret_key</h2>
AWS IAM secret key to global Avatar S3 bucket used to generate Zookeeper config - usually set in pod_defaults.sls

<h2>base_name</h2>
OBSOLETE: used a long time ago as the base name for PODs - similar to the current "client_short" grain

<h2>cert_pw</h2>
UNKNOWN: found only in arx-na-prod-km-glb-1.sls - no Salt state uses/references this pillar var

<h2>ceservice_pw</h2>
Used as the shared key when creating the CESERVICE service account - used in mongo.create_ceservice

<h2>clean_yum_metadata</h2>
Used to run "yum clean metadata" during Symphony Upgrades - this helps to prevent caching issues when switching between yum repos

<h2>client_event_logging_allowed</h2>
Used to enable/disable event collection from the client

<h2>content_export_user</h2>
Used to set the name of the Content Export User in SFE

<h2>corp</h2>
This is not a flag, but pillar info data for the old "corp" POD - (see: corp_info.sls)

<h2>default_hsm_pw</h2>
This is the password for the default HSM JCK file that is packaged in the wenger RPM - used in Zookeeper config

<h2>default_keymanager_pw</h2>
This is the default keymanager password (set in pod_defaults.sls) in case the keymanager password is not specified in the PODs pillar config file

<h2>default_relay_entity_key</h2>
This is the default relay entity key - used in Zookeeper config

<h2>dir</h2>
Used to set configs for ElasticSearch for Ensemble

<h2>dir_api_key</h2>
Used in Zookeeper config to set Ensemble client API key

<h2>dir_base_uri</h2>
Used in Zookeeper config to set Ensemble Directory server URL

<h2>dir_client_read_timeout</h2>
Used in Zookeeper config to set Ensemble read timeout

<h2>dir_client_connections_total</h2>
Used in Zookeeper config to set Ensemble max client connections total

<h2>dir_client_connections_per_route</h2>
Used in Zookeeper config to set Ensemble max client connections per route

<h2>user_connections_pending_outgoing_limit</h2>
Used in Zookeeper config to limit max outgoing pending userConnections of a user or bot -1 means no limit

<h2>dir_rapi_log_level</h2>
Used in Ensemble config to set RAPI log level

<h2>dir_rapi_vers</h2>
Used in Ensemble config to set RAPI vers

<h2>dir_repo</h2>
Used to set Ensemble Yum Repo

<h2>dir_util_vers</h2>
Used in Ensemble config to set Utilities vers

<h2>enable_allowed_domains</h2>
Used to set the "-Denable.allowed.domains" Tomcat Environment Flag (as of 5/17/2016 this is set to false for: BK,CDEL,CS,DB)

<h2>enable_analytics</h2>
Used to set the REPLACE_ME_ENABLE_ANALYTICS flag in SFE

<h2>enable_applications</h2>
Used to set the REPLACE_ME_ENABLE_APPLICATIONS flag in SFE

<h2>enable_email_notifications</h2>
Used to set the REPLACE_ME_ENABLE_EMAIL_NOTIFICATIONS flag in SFE

<h2>enable_encrypted_media</h2>
Used to set the REPLACE_ME_ENABLE_ENCRYPTED_MEDIA_FIELD flag in SFE

<h2>enable_ib_exception_workflow</h2>
Used to set the REPLACE_ME_ENABLE_IB_EXCEPTION_WORKFLOW flag in SFE

<h2>enable_optimal_performance</h2>
Used to set the REPLACE_ME_ENABLE_OPTIMAL_PERFORMANCE flag in SFE

<h2>enable_presence_picker</h2>
Used to set the REPLACE_ME_ENABLE_PRESENCE_PICKER flag in SFE

<h2>enable_read_only_chat</h2>
Used to set the REPLACE_ME_ENABLE_READ_ONLY_CHAT flag in SFE

<h2>enable_self_serve</h2>
Used to set the REPLACE_ME_ENABLE_SELF_SERVE flag in SFE

<h2>es_heap_size</h2>
Used in the ElasticSearch config states to set the heap size

<h2>eula</h2>
Used in Mongo Bootstrap to set/load the EULA text

<h2>exclude_messages_in_conversations_api</h2>
Used to set the REPLACE_ME_EXCLUDE_MESSAGES_IN_CONVERSATIONS_API flag in SFE

<h2>file_sharing_disclaimer</h2>
Used in Zookeeper config to set the "webcontroller:fileSharingDisclaimerRequired" key

<h2>firehose_host</h2>
Used in NGINX config to set the correct redirect to a designated/dedicated FireHose Host in a POD

<h2>full_name</h2>
OBSOLETE: used a long time ago as the full name for PODs - similar to the current "pod_name" grain

<h2>global_avatar_bucket</h2>
Used to specify the Global S3 bucket for storing Avatars

<h2>ha_namenode</h2>
Used in Hadoop/HBase config states to test for High Availability configurations

<h2>ha_nn1</h2>
Used in Hadoop/HBase config states to specify the first NameNode

<h2>ha_nn2</h2>
Used in Hadoop/HBase config states to specify the second NameNode

<h2>hbase_heap_size</h2>
Used in HBase config states to specify HBASE_HEAPSIZE

<h2>hostname_vers</h2>
Used in to handle old hostname formats used in older PODs - as of 5/17/2016 we've had 4 types (versions) of hostnames and looks like people want yet another version - see common/env_vars.sls

<h2>hslaves</h2>
Used in Hadoop/HBase config to set slaves list - normally references the hslaves grain - but, for initial setup of large global PODs, you can skip grains and use pillars instead

<h2>hsm_pw</h2>
Used to specify the HSM JCK password - used in Zookeeper config - initially setup by pod_config.py

<h2>hsm_type</h2>
Used to specify the HSM Type (e.g. "default" or "standard") - default is pre-generated "dev" HSM - standard is our "normal" Soft HSM JCK file generated on the Salt Master using wenger

<h2>hz_client_only</h2>
Used in Tomcat config to specify this Node should run as a Hazelcast client only - used in PODs that run dedicated Hazelcast clusters (e.g. GS or BLK)

<h2>hz_vers</h2>
Used in Hazelcast server install/config (see: symphony/install_hzserver.sls)

<h2>ib_store_type</h2>
Used in Zookeeper config to specify InfoBarrier Store type (see: "infobarrier:store.type" key)

<h2>install_keymanager</h2>
Used to install the Keymanager (e.g. relay + keyauth) - set to "False" for PODs using on-prem Keymanagers

<h2>jwt_pem_private</h2>
Used in Zookeeper config to set the "jwt:private" key - looks like JWT means Java Web Token?

<h2>jwt_pem_public</h2>
Used in Zookeeper config to set the "jwt:public" key - looks like JWT means Java Web Token?

<h2>keymanager_pw</h2>
Used in Zookeeper config to set the "relay:secret" key

<h2>keystore_pw</h2>
Used in pod_configs.sls to set the default SSL keystore password used for Tomcat and Hadoop (see: hadoop_config, solr/config, tomcat/config, zk/config_gen)

<h2>legacy_es_elb_clustername</h2>
LEGACY: prevent breakage of older PODs that used ELB name as the ElasticSearch cluster name - newer PODs use full "pod_name" - (see: elk/elasticsearch.sls and zk/config_gen.sls)

<h2>legacy_s3_bucket</h2>
LEGACY: prevent breakage of older PODs that used various forms of old names as S3 buckets - (see: zk/config_gen.sls)

<h2>local_etc_hosts</h2>
UTILITY: allows setting of entries in /etc/hosts file for any Nodes in the POD - (see: ./dns/local_etc_hosts.sls)

<h2>marketo_client_id</h2>
Used in Zookeeper config to setup Marketo tracking - usually set in pod_defaults.sls

<h2>marketo_client_secret</h2>
Used in Zookeeper config to setup Marketo tracking - usually set in pod_defaults.sls

<h2>marketo_client_uri</h2>
Used in Zookeeper config to setup Marketo tracking - usually set in pod_defaults.sls

<h2>markit</h2>
This is not a flag, but pillar info data for the old "markit" POD - (see: markit_info.sls)

<h2>master</h2>
This is not a flag, but pillar info data for the old "master" POD - (see: master_info.sls)

<h2>mock_directory</h2>
Used in Tomcat config to set the "-DmockDirectory" and "-Ddisable.connectionsVerification" flags - (see: tomcat/files/environment.jinja)

<h2>mongo_nodes</h2>
List of all Mongo Nodes in a POD - used by the salt-cloud generator (e.g. pod.create state) to build the "global" POD map

<h2>mysql_pw</h2>
UNKNOWN: only found in sym-infra-prod-chat-glb-1.sls - no states or jinja files seem to use this pillar value

<h2>pod_eid</h2>
PODs External ID - used in various places (e.g. mongo bootstrap, zk config, salt-cloud generator, etc.)

<h2>pod_id</h2>
PODs Internal ID - used in various places (e.g. mongo bootstrap, zk config, salt-cloud generator, sfe config etc.)

<h2>provider</h2>
PODs Provider (e.g. AWS) - used in conjunction with provider_services to set S3/SES/SQS services info - (see: ./common/provider_vmargs.sls)

<h2>provider_services</h2>
Used in conjuction with provider to set S3/SES/SQS services info - (see: ./common/provider_vmargs.sls)

<h2>public_pod</h2>
Used in various places to specify PODs operation as a Publicly available POD - (see: symphony/config_sfe.sls, zk/config_gen.sls)

<h2>pubnub_publish_key</h2>
Used to set PubNub (push notifications?) configs - used in Mongo Bootstrap and some release states

<h2>pubnub_subscribe_key</h2>
Used to set PubNub (push notifications?) configs - used in Mongo Bootstrap and some release states

<h2>qjm_nodes</h2>
Used in Hadoop config to set the list of Journal Nodes to use when the Hadoop cluster is operating in a HA NameNode configuration

<h2>region</h2>
OBSOLETE: - this pillar flag is largely obsolete and not used - we usually use "pod_region" in the grain

<h2>relay_entity_key</h2>
Used in Zookeeper config to set the "relay:entityKey" key

<h2>remediation_host</h2>
Used in NGINX config to set the correct redirect to a designated/dedicated Remediation Host in a POD

<h2>retention</h2>
OBSOLETE?: set in pod_defaults.sls to set users/passwords for Retentions ftp_admin, ftp_user - these may be the internal (Node-to-Node) ftp users

<h2>retention_format</h2>
used in Zookeeper config to set the PODs Context Export format (e.g. Actiance)

<h2>salt_data_dir</h2>
Used to specify the location of the Salt Masters data directory - specifically, the physical location of the "_a_binaries" directory - usually for "write" purposes

<h2>salt_masters</h2>
Used to specify the IP address of this Salt Master - used by the salt-cloud generator state (pod.create) to build a "providers" file with correct IP address back to this Salt Master

<h2>sbe_repo</h2>
SYMPHONY: used to specify the Yum Repo to install Symphony Backend RPMs from

<h2>sbe_vers</h2>
SYMPHONY: used to specify the RPM version to install - can use partial wildcards

<h2>sensu_api_pw</h2>
Used in the Monitor Server config state to setup Sensu - (see: ./monitor-server/files/api.jinja and ./monitor-server/files/uchiwa.jinja)

<h2>sensu_pw</h2>
Used in the Monitor Server and Client config states to setup Sensu - (see: ./monitor-server/files/rabbitmq.jinja and ./monitoring/files/rabbitmq.jinja)

<h2>service_mongo_vers</h2>
Used to specify the Mongo RPM version to install - can use partial wildcards

<h2>service_tomcat_vers</h2>
Used to specify the Tomcat RPM version to install - can use partial wildcards

<h2>service_zookeeper_vers</h2>
Used to specify the Zookeeper RPM version to install - can use partial wildcards

<h2>ses_vmargs</h2>
OBSOLETE: temporary flag used in APAC PODs to set SES services to us-west-2 - see common/provider_vmargs.sls state

<h2>sfe_admin_vers</h2>
SYMPHONY: used to specify the RPM version to install - can use partial wildcards

<h2>sfe_client_vers</h2>
SYMPHONY: used to specify the RPM version to install - can use partial wildcards

<h2>sfe_default_theme</h2>
SYMPHONY: used to configure a PODs default theme - (see: ./symphony/config_sfe.sls)

<h2>sfe_login_vers</h2>
SYMPHONY: used to specify the RPM version to install - can use partial wildcards

<h2>sfe_repo</h2>
SYMPHONY: used to specify the Yum Repo to install Symphony Frontend RPMs from

<h2>slave_presence</h2>
Used in Zookeeper config to set REPLACE_ME_SLAVE_PRESENCE

<h2>solr_max_heap_size</h2>
Used in Solar config state to set max heap size - (see: ./solr/config.sls currently defaults to 1400m)

<h2>solr_min_heap_size</h2>
Used in Solar config state to set min heap size - (see: ./solr/config.sls currently defaults to 1400m)

<h2>ssh_interface</h2>
Used by salt-cloud generator state (pod.create) to specify this Salt Master should use the "public" or "private_ips" network IP of the minion to ssh into and bootstrap/install salt

<h2>truststore_pw</h2>
Used in pod_configs.sls to set the default SSL truststore password used for Tomcat and Hadoop (see: hadoop_config, solr/config, tomcat/config, zk/config_gen)

<h2>twilio_account_sid</h2>
Used in the Zookeeper config to setup Twilo - This is used for the 2 Factor Auth for the Public POD

<h2>twilio_auth_token</h2>
Used in the Zookeeper config to setup Twilo - This is used for the 2 Factor Auth for the Public POD

<h2>twilio_number</h2>
Used in the Zookeeper config to setup Twilo - This is used for the 2 Factor Auth for the Public POD

<h2>twilio_messaging_sid</h2>
Used in the Zookeeper config to setup Twilo - This is used as alternative to twilio_number for widely supported countries for the 2 Factor Auth for the Public POD

<h2>twitter_pw</h2>
OBSOLETE?: Used in Mongo Bootstrap to setup Twitter feed - I think this is obsoleted now

<h2>vanity_name</h2>
Used in various places to set the URL to this PODs running Symphony webapp - specifically the DNS CNAME to the ELB (either internal and external)

<h2>vers_major</h2>
SYMPHONY: used to 1) look up the list of webapps/webclients in /srv/pillar/prod/symphony.sls 2) set the ServiceConfiguration version in Zookeeper

<h2>vers_minor</h2>
SYMPHONY: used to 1) look up the list of webapps/webclients in /srv/pillar/prod/symphony.sls 2) set the ServiceConfiguration version in Zookeeper

<h2>vers_patch</h2>
SYMPHONY: used to 1) look up the list of webapps/webclients in /srv/pillar/prod/symphony.sls 2) set the ServiceConfiguration version in Zookeeper

<h2>webrtc_alias_apikey</h2>
Used to setup Symphony Screen Share using WebRTC - (see: ./release/config_webrtc.sls)

<h2>webrtc_base_url</h2>
Used to setup Symphony Screen Share using WebRTC - (see: ./release/config_webrtc.sls)

<h2>webrtc_group_alias_apikey</h2>
Used to setup Symphony Screen Share using WebRTC - (see: ./release/config_webrtc.sls)

<h2>webrtc_password</h2>
Used to setup Symphony Screen Share using WebRTC - (see: ./release/config_webrtc.sls)

<h2>webrtc_user</h2>
Used to setup Symphony Screen Share using WebRTC - (see: ./release/config_webrtc.sls)

<h2>xpod_servers</h2>
Used to set the list of XPOD servers - (see: ./xpod/config.sls and ./zk/config_gen.sls)

<h2>zookeepers</h2>
List of all Zookeeper Nodes in a POD - settable in pillars, but usually overridden from the grains
