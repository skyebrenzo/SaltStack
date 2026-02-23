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

sssd:
  pkg.installed:
    - name: sssd
    - refresh: True

authconfig:
  pkg.installed:
    - name: authconfig
    - version: {{ foxpass_authconfig_version }}
    - refresh: True

{% if 'meta-data' in is_aws %}
/etc/foxpass/foxpass_ssh_keys.sh:
  file.managed:
    - source: salt://infra/services/foxpass/client/foxpass_ssh_keys_aws.sh.jinja
    - user: root
    - group: root
    - mode: 700
    - template: jinja
    - makedirs: True
    - defaults:
        foxpass_api_key: {{ foxpass_api_key }}
    - require:
      - pkg: sssd
      - pkg: authconfig
{% else %}
/etc/foxpass/foxpass_ssh_keys.sh:
  file.managed:
    - source: salt://infra/services/foxpass/client/foxpass_ssh_keys.sh.jinja
    - user: root
    - group: root
    - mode: 700
    - template: jinja
    - makedirs: True
    - defaults:
        foxpass_api_key: {{ foxpass_api_key }}
    - require:
      - pkg: sssd
      - pkg: authconfig
{% endif %}

authconfig_run:
  cmd.run:
    - name: authconfig --enablesssd --enablesssdauth --enablelocauthorize --enableldap --enableldapauth --ldapserver='{{foxpass_ldap_uri}}' --disableldaptls --ldapbasedn='{{foxpass_base_dn}}' --enablemkhomedir --enablecachecreds --update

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

add_sshd_lines:
 file.blockreplace:
   - name: /etc/ssh/sshd_config
   - marker_start: "# If you want to change the port on a SELinux system, you have to tell"
   - marker_end: "# SELinux about this change."
   - content: |
       AuthorizedKeysCommand           /etc/foxpass/foxpass_ssh_keys.sh
       AuthorizedKeysCommandUser       root
   - show_changes: True
   - append_if_not_found: False

/etc/sudoers.d/95-foxpass-sudo:
  file.managed:
    - source: salt://infra/services/foxpass/client/95-foxpass-sudo.jinja
    - template: jinja
    - mode: 440
    - makedirs: True
    - defaults:
        foxpass_sudo_group: {{ foxpass_sudo_group }}

sssd_stop_service:
  service.dead:
    - name: sssd
    - require:
      - pkg: sssd
      - pkg: authconfig

sssd_service_start:
  service.running:
    - name: sssd
    - enable: True
    - require:
      - pkg: sssd
      - pkg: authconfig

sshd_stop_service:
  service.dead:
    - name: sshd

sshd_service_start:
  service.running:
    - name: sshd
