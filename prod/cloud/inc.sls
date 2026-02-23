
{% set client_short = salt['pillar.get']('client_short') -%}
{% set client_group = salt['pillar.get']('client_group', 'na') -%}
{% set pod_env = salt['pillar.get']('pod_env') -%}
{% set pod_type = salt['pillar.get']('pod_type') -%}
{% set pod_region = salt['pillar.get']('pod_region') -%}
{% set pod_logical_region = salt['pillar.get']('pod_logical_region', 'glb') -%}
{% set pod_instance = salt['pillar.get']('pod_instance', '1') -%}
{% set pod_name = client_short + '-' + client_group + '-' + pod_env + '-' + pod_type + '-' + pod_logical_region + '-' + pod_instance -%}
{% set pod_config = pod_name -%}
{% set pod_defaults = 'pod_defaults' -%}

{% set pod_name_underscores = pod_name.replace('-', '_') -%}
{% set pod_region_underscores = pod_region.replace('-', '_') -%}

{% set short_region = salt['pillar.get']('aws_info:regions:' + pod_region + ':short_name') -%}
{% set av1_profile_prefix = pod_name_underscores + '_' + short_region + '_1' -%}
{% set av2_profile_prefix = pod_name_underscores + '_' + short_region + '_2' -%}
{% set av3_profile_prefix = pod_name_underscores + '_' + short_region + '_3' -%}
{% set hostname_prefix = client_short + '-' + client_group + '-' + pod_env + '-' + short_region -%}
{% set hostname_prefix_2 = pod_name + '-' + short_region  -%}

{% set pod_id = salt['pillar.get'](pod_config + ':pod_id') -%}
{% set pod_eid = salt['pillar.get'](pod_config + ':pod_eid') -%}
{% if pod_eid is not defined or pod_eid == '' -%}
{% set pod_eid = salt['pillar.get'](pod_config + ':pod_id') -%}
{% endif -%}
{% set vanity_name = salt['pillar.get'](pod_config + ':vanity_name', 'vanity_name') -%}

{% set profiles_servers_list = ['allinone','monitor','ensemble','xpod','vpn','salt','nginx','km','flex','logstash','jenkins'] -%}
{% set old_profiles_servers_list = ['hadoop','kafka','mongo','monitor','solr','tomcat','sftp','xpod','zookeeper','allinone','ensemble','logstash','jenkins'] -%}
{% set maps_servers_list = ['hadoop','kafka','mongo','monitor','solr','tomcat','sftp','xpod','zookeeper','vpn','salt','nginx','km','logstash','jenkins'] -%}

{% set repo_user = 'centos' -%}
{% set repo_group = 'devops' -%}
