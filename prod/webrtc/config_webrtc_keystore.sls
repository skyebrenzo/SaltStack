{% from 'common/env_vars.sls' import pod_name,pod_defaults,stype %}
{% from 'webrtc/inc.sls' import vanity_name,webrtc_keystore_name %}

{% set unique_keystore = salt['pillar.get'](pod_name + ':onprem_rtc_media', False)  %}

{% if stype == 'tomcat' or 'tomcat' in stype %}
{% set use_vault = salt['pillar.get'](pod_defaults + ':vault:enable:webrtc', False) %}
{% set use_vault = salt['pillar.get'](pod_name + ':vault:enable:webrtc', use_vault) %}

{% if webrtc_keystore_name is not defined or webrtc_keystore_name == '' %}

webrtc_config_keystore_no_keystore_name:
  cmd.run:
    - name: echo {{ pod_name }} has no WebRtc Keystore defined.

{% else %}

{% if use_vault %}

{% if unique_keystore %}

webrtc_config_unique_keystore:
  vault_file.managed:
    - name: {{ webrtc_keystore_name }}
    - vault_path: {{ salt['certs_vault.get_cert_vault_path']('webrtc.keystore', pod_name) }}
    - vault_key: jks_keystore_b64
    - user: tomcat
    - group: tomcat
    - mode: 640
    - encoding: base64

{% else %}

webrtc_config_keystore:
  vault_file.managed:
    - name: {{ webrtc_keystore_name }}
    - vault_path: {{ salt['certs_vault.get_cert_vault_path']('webrtc.keystore') }}
    - vault_key: jks_keystore_b64
    - user: tomcat
    - group: tomcat
    - mode: 640
    - encoding: base64

{% endif %}

{% else %}

{% if unique_keystore %}
webrtc_config_unique_keystore:
  file.managed:
    - name: {{ webrtc_keystore_name }}
    - source: salt://_a_binaries/certs/webrtc/{{vanity_name}}_webrtc.keystore
    - user: tomcat
    - group: tomcat
    - mode: 640

{% else %}

webrtc_config_keystore:
  file.managed:
    - name: {{ webrtc_keystore_name }}
    - source: salt://_a_binaries/certs/webrtc/webrtc.keystore
    - user: tomcat
    - group: tomcat
    - mode: 640

{% endif %}

{% endif %}
{% endif %}
{% endif %}
