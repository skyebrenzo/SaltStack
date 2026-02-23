# ===================================================================================
# Helper function - create the run directory
#
# Authors:
#   Francisco Portillo
#   CFabri
# ===================================================================================

{% from 'apps/esd/common/files/env_variables.jinja'    import host_esd_build_dir with context %}

{{host_esd_build_dir}}-create:
  file.directory:
    - name: {{host_esd_build_dir}}
    - user: root
    - group: root
    - mode: 750
    - makedirs: True
