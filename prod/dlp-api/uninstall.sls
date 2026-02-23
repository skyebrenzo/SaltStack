{% from 'common/env_vars.sls' import stype %}
{% from 'dlp-api/inc.sls' import dlp_rpm,dlp_install_dir,dlp_log_dir %}

{% if dlp_rpm == true and 'tomcat' in stype %}

dlp-api_uninstall:
  pkg.removed:
    - name: dlp-api
    - version: '*'

dlp_config_logs_dir_uninstall:
  file.absent:
    - name: {{ dlp_log_dir }}

dlp_config_install_dir_uninstall:
  file.absent:
    - name: {{ dlp_install_dir }}

dlp-api_service_uninstall:
  file.absent:
    - name: /lib/systemd/system/dlp-api.service

dlp-api_service_symlink_uninstall:
  file.absent:
    - name: /etc/systemd/system/dlp-api.service

{% endif %}
