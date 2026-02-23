{% from 'common/env_vars.sls' import client_short,stype,pod_defaults %}

{% set company_id = client_short %}
{% set admin_hash = salt ['pillar.get'](pod_defaults + ':SymphonySFTPAdminPasswordHash') %}
{% set retention_hash = salt ['pillar.get'](pod_defaults + ':SymphonyRetentionAppPasswordHash') %}
{% if stype == 'sftp' or 'sftp' in stype %}

sftpadmin:
  group.present

sftponly:
  group.present

SymphonySFTPAdmin:
  user.present:
    - password: {{admin_hash}}
    - enforce_password: false
    - groups:
      - sftpadmin

SymphonyRetentionAPP:
  user.present:
    - shell: /sbin/nologin
    - home: /retention
    - password: {{retention_hash}}
    - enforce_password: false
    - groups:
      - sftponly

{{ company_id }}-contentexport:
  user.present:
    - shell: /sbin/nologin
    - home: /retention
    - password: '*'
    - enforce_password: false
    - groups:
      - sftponly

{% endif %}
