{% from 'common/env_vars.sls' import hostname,pod_name,domain,user,group,stype,pod_eid,public_pod,pod_defaults,pod_config,
                                     env, webrtc_signaling_appid, webrtc_keystore_name %}

{# audio-video configuration #}
{% set av_system_default = salt['pillar.get'](pod_defaults + ':av_system_default', True)  %}
{% set av_default_value = salt['pillar.get'](pod_defaults + ':av_default_value', True)  %}
{% set av_default_editable = salt['pillar.get'](pod_defaults + ':av_default_editable', True)  %}
{% set av_master_isset = salt['pillar.get'](pod_defaults + ':av_master_isset', False)  %}
{% set av_master_value = salt['pillar.get'](pod_defaults + ':av_master_value', True)  %}
{% set av_entit_visible = salt['pillar.get'](pod_defaults + ':av_entit_visible', True)  %}


{% set av_user_defaultValue = salt['pillar.get'](pod_defaults + ':av_user_defaultValue', false)  %}
{% set av_user_defaultValue = salt['pillar.get'](pod_name + ':av_user_defaultValue', av_user_defaultValue)  %}

{% set webrtc_base_url = salt['pillar.get'](pod_defaults + ':webrtc_base_url', '')  %}
{% set webrtc_base_url = webrtc_base_url if webrtc_base_url is not none else ''  %}

{% set webrtc_user = salt['pillar.get'](pod_defaults + ':webrtc_user', '')  %}
{% set webrtc_user = webrtc_user if webrtc_user is not none else ''  %}

{% set webrtc_password = salt['pillar.get'](pod_defaults + ':webrtc_password', '')  %}
{% set webrtc_password = webrtc_password if webrtc_password is not none else ''  %}

{% set webrtc_alias_apikey = salt['pillar.get'](pod_defaults + ':webrtc_alias_apikey', '')  %}
{% set webrtc_alias_apikey = webrtc_alias_apikey if webrtc_alias_apikey is not none else ''  %}

{% set webrtc_alias_group_apikey = salt['pillar.get'](pod_defaults + ':webrtc_alias_group_apikey', '')  %}
{% set webrtc_alias_group_apikey = webrtc_alias_group_apikey if webrtc_alias_group_apikey is not none else ''  %}

{% set webrtc_max_group_size = salt['pillar.get'](pod_defaults + ':webrtc_max_group_size', '')  %}
{% set webrtc_hosts_domain = salt['pillar.get'](pod_defaults + ':webrtc_hosts_domain', '')  %}
{#% set webrtc_signaling_appid = salt['pillar.get'](pod_defaults + ':webrtc_signaling_appid', '')  %#}
{#% set webrtc_keystore_name = salt['pillar.get'](pod_defaults + ':webrtc_keystore_name', '')  %#}
{% set webrtc_keystore_password = salt['pillar.get'](pod_defaults + ':webrtc_keystore_password', '')  %}

{# end audio-video configuration #}

{% set mongo_exe = '/opt/mongo/bin/mongo' %}

{% set mongo_list = salt['grains.get']('mongos', '') %}
{% set mongo_separator = domain + ':27017,' %}
{% set mongo_servers = mongo_list|join(mongo_separator) + domain + ':27017' %}


{% if webrtc_keystore_name is not defined or webrtc_keystore_name == '' %}

webrtc_config_keystore_no_keystore_name:
  cmd.run:
    - name: echo {{ pod_name }} has no WebRtc Keystore defined.

{% else %}

webrtc_config_keystore:
  file.managed:
    - name: {{ webrtc_keystore_name }}
    - source: salt://rtc_keystore
    - mode: 644

{% endif %}

{% if stype == 'mongo' or 'mongo' in stype %} #{

mongo_webrtc_config_script_prerequisite:
  file.directory:
    - name: /data/bin
    - user: {{ user }}
    - group: {{ group }}
    - dir_mode: 755
    - file_mode: 755
    - recurse:
        - user
        - group
        - mode

mongo_webrtc_config_script_init:
  file.managed:
    - name: /data/bin/collab_rtc.js
    - source: salt://mongo/files/collab_rtc.jinja
    - mode: 644
    - user: {{ user }}
    - group: {{ group }}
    - template: jinja
    - defaults:
        baseUrl: {{ webrtc_base_url }}
        user: {{ webrtc_user }}
        password: {{ webrtc_password }}
        aliasApiKey: {{ webrtc_alias_apikey }}
        aliasGroupApiKey: {{ webrtc_alias_group_apikey }}
        maxGroupSize: {{ webrtc_max_group_size }}
        hostsDomain: {{ webrtc_hosts_domain }}
        webrtc_signaling_appid: {{ webrtc_signaling_appid }}
        webrtc_keystore_name: {{ webrtc_keystore_name }}
        webrtc_keystore_password: {{ webrtc_keystore_password }}
        av_system_default: {{ av_system_default }}
        av_default_value: {{ av_default_value }}
        av_default_editable: {{ av_default_editable }}
        av_master_isset: {{ av_master_isset }}
        av_master_value: {{ av_master_value }}
        av_entit_visible: {{ av_entit_visible }}
        av_user_defaultValue: {{ av_user_defaultValue }}
    - showdiff: False

mongo_rtc_config_script_exec:
  cmd.run:
    - shell: /bin/bash
    - name: {{ mongo_exe }} {{ mongo_servers }}/maestro --ssl --sslAllowInvalidCertificates /data/bin/collab_rtc.js
    - failhard: True

{% endif %} #}
