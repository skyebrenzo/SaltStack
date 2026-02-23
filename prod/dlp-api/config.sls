{% from 'common/env_vars.sls' import stype,hostname,domain,zk_quorum %}
{% from 'dlp-api/inc.sls' import dlp_rpm %}

{% if dlp_rpm == true and 'tomcat' in stype %}

{% from 'infra/security/assets/inc.sls' import security_apps_dir %}
{% from 'common/jolokia.sls' import jolokia_jar, dlp_api_jolokia -%}
{% from 'dlp-api/inc.sls' import
  dlp_rpm,dlp_install_dir,dlp_log_dir,dlp_log_level,
  dlp_console_log_level,dlp_user,dlp_group,dlp_healthcheck_port,
  dlp_service_port,dlp_version,ceservice_pw %}

dlp_config_logs_dir:
  file.directory:
    - name: {{ dlp_log_dir }}
    - makedirs: True
    - user: {{ dlp_user }}
    - group: {{ dlp_group }}
    - dir_mode: 755
    - file_mode: 644
    - recurse:
      - user
      - group
      - mode

dlp-api_log_config:
  file.managed:
    - name: {{ dlp_install_dir }}/log4j2.xml
    - source: salt://dlp-api/templates/log4j2.xml
    - user: {{ dlp_user }}
    - group: {{ dlp_group }}
    - mode: 0440
    - template: jinja
    - defaults:
        log_dir: {{ dlp_log_dir }}
        log_level: {{ dlp_log_level }}
        console_log_level: {{ dlp_console_log_level }}

dlp-api_support_portal_cert:
  file.managed:
    - name: {{ dlp_install_dir }}/support-portal.cert
    - source: /data/tomcat/certs/support-portal.cert
    - user: {{ dlp_user }}
    - group: {{ dlp_group }}
    - mode: 0440

dlp-api_startup:
  file.managed:
    - name: {{ dlp_install_dir }}/startup.sh
    - source: salt://dlp-api/templates/startup.sh
    - user: {{ dlp_user }}
    - group: {{ dlp_group }}
    - mode: 0440
    - template: jinja
    - defaults:
        dlp_install_dir: {{ dlp_install_dir }}
        dlp_log_dir: {{ dlp_log_dir }}
        dlp_log_level: {{ dlp_log_level }}
        hostname: {{ hostname }}
        domain: {{ domain }}
        jolokia_jar: {{ jolokia_jar }}
        dlp_api_jolokia: {{ dlp_api_jolokia }}

dlp-api_conf:
  file.managed:
    - name: {{ dlp_install_dir }}/dlp-api.conf
    - source: salt://dlp-api/templates/dlp-api.jinja
    - user: {{ dlp_user }}
    - group: {{ dlp_group }}
    - mode: 0440
    - template: jinja
    - defaults:
        zk_quorum: {{ zk_quorum }}
        ceservice_pw: {{ ceservice_pw }}
        healthcheck_port: {{ dlp_healthcheck_port }}
        service_port: {{ dlp_service_port }}

dlp-api_service:
  file.managed:
    - name: /lib/systemd/system/dlp-api.service
    - source: salt://dlp-api/templates/dlp-api.service
    - user: root
    - group: root
    - mode: 0644
    - template: jinja
    - defaults:
        dlp_install_dir: {{ dlp_install_dir }}

dlp-api_service_symlink:
  file.symlink:
    - name: /etc/systemd/system/dlp-api.service
    - target: /lib/systemd/system/dlp-api.service
    - user: {{ dlp_user }}
    - group: {{ dlp_group }}
    - mode: 0644

{% endif %}
