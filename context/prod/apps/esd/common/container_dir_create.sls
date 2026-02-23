# ===================================================================================
# Helper function - create the run directory
#
# Authors:
#   Francisco Portillo
#   CFabri
# ===================================================================================

{% from 'apps/esd/common/files/env_variables.jinja'    import host_nginx_log_dir,host_esd_log_dir,host_esd_home_dir with context %}

{{host_nginx_log_dir}}-nginx-log-create:
  file.directory:
    - name: {{host_nginx_log_dir}}
    - user: root
    - group: root
    - mode: 750
    - makedirs: True

{{host_esd_log_dir}}-esd-log-create:
  file.directory:
    - name: {{host_esd_log_dir}}
    - user: root
    - group: root
    - mode: 750
    - makedirs: True

{{host_esd_home_dir}}-esd-home-create:
  file.directory:
    - name: {{host_esd_home_dir}}
    - user: root
    - group: root
    - mode: 750
    - makedirs: True
