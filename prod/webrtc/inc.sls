{# Configure WebRTC in Mongo #}
{# webrtc variables - pillar values: #}
{% from 'common/env_vars.sls' import stype,pod_name,pod_defaults,hostname,domain,env %}

{% set mongo_script = 'config_webrtc.js' %}
{% set mongo_script_jinja = 'config_webrtc.jinja' %}
{% set utils_dir = '/data/utils' %}
{% set hotfixes_dir = '/data/utils/hotfixes' %}
{% set mongo_exe = '/opt/mongo/bin/mongo' %}
{% set run_hotfix = 'run_mongo_hotfix.sh' %}
{% set user = 'mongod' %}
{% set group = 'mongod' %}

{% set vanity_name = salt['pillar.get'](pod_name + ':vanity_name') %}

{# start jitsi configuration #}

{% set webrtc_hosts_domain = salt['pillar.get'](pod_defaults + ':webrtc_hosts_domain', '')  %}
{% set webrtc_hosts_domain = salt['pillar.get'](pod_name + ':webrtc_hosts_domain', webrtc_hosts_domain)  %}
{% set webrtc_hosts_domain = webrtc_hosts_domain if webrtc_hosts_domain is not none else ''  %}

{% set webrtc_conf_url = salt['pillar.get'](pod_defaults + ':webrtc_conf_url', 'https://' + vanity_name + '.symphony.com/rtc/cs')  %}
{% set webrtc_conf_url = salt['pillar.get'](pod_name + ':webrtc_conf_url', webrtc_conf_url)  %}

{% set webrtc_signaling_appid = salt['pillar.get'](pod_defaults + ':webrtc_signaling_appid', '')  %}
{% set webrtc_signaling_appid = salt['pillar.get'](pod_name + ':webrtc_signaling_appid', webrtc_signaling_appid)  %}
{% set webrtc_signaling_appid = webrtc_signaling_appid if webrtc_signaling_appid is not none else ''  %}

{% set webrtc_keystore_name = salt['pillar.get'](pod_defaults + ':webrtc_keystore_name', '')  %}
{% set webrtc_keystore_name = salt['pillar.get'](pod_name + ':webrtc_keystore_name', webrtc_keystore_name)  %}
{% set webrtc_keystore_name = webrtc_keystore_name if webrtc_keystore_name is not none else ''  %}

{% set webrtc_keystore_password = salt['pillar.get'](pod_defaults + ':webrtc_keystore_password', '')  %}
{% set webrtc_keystore_password = salt['pillar.get'](pod_name + ':webrtc_keystore_password', webrtc_keystore_password)  %}
{% set webrtc_keystore_password = webrtc_keystore_password if webrtc_keystore_password is not none else ''  %}

{# end jitsi configuration #}

{# start feature configuration #}

{% set webrtc_organizer_less = salt['pillar.get'](pod_defaults + ':webrtc_organizer_less', False)  %}
{% set webrtc_organizer_less = salt['pillar.get'](pod_name + ':webrtc_organizer_less', webrtc_organizer_less)  %}
{% set webrtc_organizer_less = webrtc_organizer_less if webrtc_organizer_less is not none else False  %}

{% set webrtc_audit_trail = salt['pillar.get'](pod_defaults + ':webrtc_audit_trail', False)  %}
{% set webrtc_audit_trail = salt['pillar.get'](pod_name + ':webrtc_audit_trail', webrtc_audit_trail)  %}
{% set webrtc_audit_trail = webrtc_audit_trail if webrtc_audit_trail is not none else False  %}

{% set webrtc_content_export = salt['pillar.get'](pod_defaults + ':webrtc_content_export', False)  %}
{% set webrtc_content_export = salt['pillar.get'](pod_name + ':webrtc_content_export', webrtc_content_export)  %}
{% set webrtc_content_export = webrtc_content_export if webrtc_content_export is not none else False  %}

{% set webrtc_large_meetings = salt['pillar.get'](pod_defaults + ':webrtc_large_meetings', False)  %}
{% set webrtc_large_meetings = salt['pillar.get'](pod_name + ':webrtc_large_meetings', webrtc_large_meetings)  %}
{% set webrtc_large_meetings = webrtc_large_meetings if webrtc_large_meetings is not none else False  %}

{% set webrtc_max_participants = salt['pillar.get'](pod_defaults + ':webrtc_max_participants', 25)  %}
{% set webrtc_max_participants = salt['pillar.get'](pod_name + ':webrtc_max_participants', webrtc_max_participants)  %}
{% set webrtc_max_participants = webrtc_max_participants if webrtc_max_participants is not none else 25  %}

{% set webrtc_max_participants_large = salt['pillar.get'](pod_defaults + ':webrtc_max_participants_large', 50)  %}
{% set webrtc_max_participants_large = salt['pillar.get'](pod_name + ':webrtc_max_participants_large', webrtc_max_participants_large)  %}
{% set webrtc_max_participants_large = webrtc_max_participants_large if webrtc_max_participants_large is not none else 50  %}

{# end feature configuration #}
