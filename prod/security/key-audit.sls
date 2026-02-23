{% from 'common/env_vars.sls' import env,user,group,stype,pod_defaults,pod_config,default_user,default_group -%}

{% from 'security/env_vars.sls' import sftp_url -%}

{% set bin_dir = '/data/bin' %}
{% set master_user = salt['pillar.get'](pod_defaults + ':security_audit' + ':sftp' + ':user') %}
{% set master_key = salt['pillar.get'](pod_defaults + ':security_audit' + ':sftp' + ':password') %}

{% set install_keymanager = salt['pillar.get'](pod_config + ':install_keymanager') %}
{% if install_keymanager is not defined or install_keymanager == '' %}
    {% set install_keymanager = salt['pillar.get'](pod_defaults + ':install_keymanager', True) %}
{% endif %}

{% if stype == 'tomcat' or 'tomcat' in stype %}
  {% if install_keymanager %}

{% set KEY_AUDIT = "keymanager_audit" %}

bin_dir:
  file.directory:
    - name: {{ bin_dir }}
    - mode: 755
    - user: {{ default_user }}
    - group: {{ default_group }}

security_key_audit:
  file.managed:
    - source: salt://security/files/auditrules.sh
    - name: /data/bin/auditrules.sh
    - template: jinja
    - user: {{ user }}
    - group: {{ group }}
    - mode: 750
    - defaults:
        sftp_url: {{ sftp_url }}
        master_user: {{ master_user }}
        master_key: {{ master_key }}

/data/audit/:
  file.directory:
    - user: {{ user }}
    - group: {{ group }}
    - dir_mode: 755
    - file_mode: 644
    - recurse:
      - user
      - group
      - mode

{% if env == 'stage' or env == 'uat' or env == 'prod' %}

security_key_audit_crontab_present:
  cron.present:
    - name: /data/bin/auditrules.sh > /tmp/security_key_audit.out 2>&1
    - identifier: {{ KEY_AUDIT }}
    - user: root
    - hour: 1
    - minute: 0

{% else %}

security_key_audit_crontab_absent:
  cron.absent:
    - name: /data/bin/auditrules.sh > /tmp/security_key_audit.out 2>&1
    - identifier: {{ KEY_AUDIT }}
    - user: root

{% endif %}

  {% endif %}
{% endif %}
