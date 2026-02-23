# Filename:     configure_inputs.sls
# Description:  Configures the Splunk deployed input app that configures the log file inputs
# Note:         Uses /data/salt/splunk/sre-splunk-deployment-apps which is versioned from
#               a separate Github repo.  Make sure to obtain latest version before 
#               running this salt state.
#               Splunk Deployment Apps: https://github.com/SymphonyOSF/sre-splunk-deployment-apps

{% set splunk_type = 'deployment-server' %}

{% import 'splunk/lib/vars.sls' as vars with context %}

deploy_splunk_apps:
  file.recurse:
    - name: {{ vars.splunk_deploy_app_path }}
    - source: salt://splunk/sre-splunk-deployment-apps/
    - user: splunk
    - group: splunk
    - dir_mode: 755
    - file_mode: 644
    - template: jinja
    - makedirs: True
    - exclude_pat: README.md
    - recurse:
      - user
      - group
      - mode

# Server must be reloaded for configuration to be recognized
reload_deploy_server:
  cmd.run:
    - name: {{ vars.splunk_bin }} reload deploy-server {{ vars.splunk_bin_auth }}
    - runas: splunk
