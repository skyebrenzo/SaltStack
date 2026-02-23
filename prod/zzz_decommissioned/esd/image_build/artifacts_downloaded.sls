# State to download ES Dashboard artifacts from Artifactory.
#
# Depends on Artifactory credentials have been passed in to work.
#
# We are not using the packg.installed salt state because we agreed not to pack the ES Dashboard in rpms,
# since all the services all already packed in their own executable .jar files. We are using docker images instead.
#
# This is a jinja template to be populated by variables from vars.jinja.
# These variables may have default values that can be overridden by passing the related pillars in the command line.
# Read the comments on vars.jinja for a detailed description on each one of them.
#
# Authors:
#   Francisco Portillo < fportillo@daitangroup.com >
#

# Jinja var import
{%
  from 'esd/image_build/files/vars.jinja' import
    artifactory_user,
    artifactory_password,
    dashboard_app_version,
    dashboard_app_build,
    esd_temp_dir,env
    with context
%}



include:
  - esd.deploy_run.pillars_validated

esd-dashboard-artifacts-donwloaded:
  cmd.run:
    - name: |
        wget -O {{esd_temp_dir}}/dashboard.jar --http-user={{ artifactory_user }} --http-password='{{ artifactory_password }}' "https://repo.symphony.com/artifactory/cip-local-dev/com/symphony/esdashboard/{{ dashboard_app_version }}/{{ dashboard_app_build }}/backend/dashboardapp/target/dashboard.jar"
        wget -O {{esd_temp_dir}}/puller.jar --http-user={{ artifactory_user }} --http-password='{{ artifactory_password }}' "https://repo.symphony.com/artifactory/cip-local-dev/com/symphony/esdashboard/{{ dashboard_app_version }}/{{ dashboard_app_build }}/backend/puller/target/puller.jar"
        wget -O {{esd_temp_dir}}/collector.jar --http-user={{ artifactory_user }} --http-password='{{ artifactory_password }}' "https://repo.symphony.com/artifactory/cip-local-dev/com/symphony/esdashboard/{{ dashboard_app_version }}/{{ dashboard_app_build }}/backend/collector/target/collector.jar"
        wget -O {{esd_temp_dir}}/dist.zip --http-user={{ artifactory_user }} --http-password='{{ artifactory_password }}' "https://repo.symphony.com/artifactory/cip-local-dev/com/symphony/esdashboard/{{ dashboard_app_version }}/{{ dashboard_app_build }}/dist.zip"
    - require:
      - sls: esd.deploy_run.pillars_validated

{% from 'infra/security/assets/inc.sls' import security_symphony_ca_asset_dir %}
{% if env == 'dev' or env == 'qa' %}

{% for file in ['symphony-full-chain-infra1-dev-qa.pem','symphony-full-chain-infra2-dev-qa.pem'] %}

esd-dasboard-dev-ca-downloaded_{{ file |replace(".", "_") }}:
   file.managed:
    - name: {{esd_temp_dir}}/{{ file }}
    - source: salt://_a_binaries/certs/{{ security_symphony_ca_asset_dir }}/{{ file }}
    - user: root
    - group: root
    - mode: 640

esd-dasboard-dev-ca-convert-der_{{ file |replace(".", "_") }}:
   cmd.run:
     - name: |
         cd {{esd_temp_dir}}
         openssl x509 -outform der -in {{ file }} -out {{esd_temp_dir}}/{{ file |replace(".pem", ".der") }}

{% endfor %}
{% elif env == 'prod' or env == 'uat' or env == 'stage' %}
{% for file in ['symphony-full-chain-infra1-prod-uat.pem','symphony-full-chain-infra2-prod-uat.pem'] %}
esd-dasboard-prod-uat-ca-downloaded_{{ file |replace(".", "_") }}:
   file.managed:
    - name: {{esd_temp_dir}}/{{ file }}
    - source: salt://_a_binaries/certs/{{ security_symphony_ca_asset_dir }}/{{ file }}
    - user: root
    - group: root
    - mode: 640

esd-dasboard-prod-uat-ca-convert-der_{{ file |replace(".", "_") }}:
    cmd.run:
      - name: |
          cd {{esd_temp_dir}}
          openssl x509 -outform der -in {{ file }} -out {{esd_temp_dir}}/{{ file |replace(".pem", ".der") }}

{% endfor %}

{% endif -%}
