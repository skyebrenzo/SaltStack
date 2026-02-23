{% set foxpass_api_key    = salt['pillar.get']('pod_defaults:foxpass_api_key', '')  %}
{% set foxpass_base_dn    = salt['pillar.get']('pod_defaults:foxpass_base_dn', '')  %}
{% set foxpass_bind_user  = salt['pillar.get']('pod_defaults:foxpass_bind_user', '') %}
{% set foxpass_bind_pw    = salt['pillar.get']('pod_defaults:foxpass_bind_pw', '') %}
{% set foxpass_ldap_uri   = salt['pillar.get']('pod_defaults:foxpass_ldap_uri', '') %}
{% set foxpass_api_url    = salt['pillar.get']('pod_defaults:foxpass_api_url', '') %}
{% set foxpass_sudo_group = salt['pillar.get']('pod_defaults:foxpass_sudo_group', '') %}
{% set foxpass_ssd_version = salt['pillar.get']('pod_defaults:foxpass_ssd_version', '') %}
{% set foxpass_authconfig_version = salt['pillar.get']('pod_defaults:foxpass_authconfig_version', '') %}
{% set is_aws = salt['cmd']['run']('curl -s http://169.254.169.254/1.0/') -%}

/etc/sssd/sssd.conf:
  file.managed:
    - source: salt://infra/services/foxpass/client/sssd.conf.jinja
    - user: root
    - group: root
    - mode: 600
    - template: jinja
    - makedirs: True
    - defaults:
        foxpass_ldap_uri: {{ foxpass_ldap_uri }}
        foxpass_base_dn: {{ foxpass_base_dn }}
        foxpass_bind_user: {{ foxpass_bind_user }}
        foxpass_bind_pw: {{ foxpass_bind_pw }}

sssd_stop_service:
  service.dead:
    - name: sssd

sssd_service_start:
  service.running:
    - name: sssd
    - enable: True

sshd_stop_service:
  service.dead:
    - name: sshd

sshd_service_start:
  service.running:
    - name: sshd
