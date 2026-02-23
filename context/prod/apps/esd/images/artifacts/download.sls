# ===================================================================================
# Download service jars and front end (dist.zip) artifacts from artifactory;
# update cacerts with Symphony CA certs
# These will all get built into images
#
# Authors:
#   CFabri
#   Francisco Portillo
# ===================================================================================

{% from 'apps/esd/common/files/env_variables.jinja'        import host_esd_build_dir,dashboard_app_version,dashboard_app_build,env with context %}
{% from 'apps/esd/images/files/artifacts_vars.jinja'   import artifactory_user,artifactory_password with context %}

esd-images-docker-artifacts-downloaded:
  cmd.run:
    - name: |
        wget -O {{host_esd_build_dir}}/dashboard.jar --http-user={{ artifactory_user }} --http-password='{{ artifactory_password }}' "https://repo.symphony.com/artifactory/cip-local-dev/com/symphony/esdashboard/{{ dashboard_app_version }}/{{ dashboard_app_build }}/backend/dashboardapp/target/dashboard.jar"
        wget -O {{host_esd_build_dir}}/puller.jar    --http-user={{ artifactory_user }} --http-password='{{ artifactory_password }}' "https://repo.symphony.com/artifactory/cip-local-dev/com/symphony/esdashboard/{{ dashboard_app_version }}/{{ dashboard_app_build }}/backend/puller/target/puller.jar"
        wget -O {{host_esd_build_dir}}/collector.jar --http-user={{ artifactory_user }} --http-password='{{ artifactory_password }}' "https://repo.symphony.com/artifactory/cip-local-dev/com/symphony/esdashboard/{{ dashboard_app_version }}/{{ dashboard_app_build }}/backend/collector/target/collector.jar"
        wget -O {{host_esd_build_dir}}/dist.zip      --http-user={{ artifactory_user }} --http-password='{{ artifactory_password }}' "https://repo.symphony.com/artifactory/cip-local-dev/com/symphony/esdashboard/{{ dashboard_app_version }}/{{ dashboard_app_build }}/dist.zip"

{% from 'infra/security/assets/inc.sls' import security_symphony_ca_asset_dir %}
{% if env == 'dev' or env == 'qa' %}

{% for file in ['symphony-full-chain-infra1-dev-qa.pem','symphony-full-chain-infra2-dev-qa.pem'] %}

esd-images-docker-artifacts-downloaded-dev-ca{{ file |replace(".", "_") }}:
   file.managed:
    - name: {{host_esd_build_dir}}/{{ file }}
    - source: salt://_a_binaries/certs/{{ security_symphony_ca_asset_dir }}/{{ file }}
    - user: root
    - group: root
    - mode: 640

esd-images-docker-artifacts-downloaded-dev-ca-convert-der-{{ file |replace(".", "_") }}:
   cmd.run:
     - name: |
         cd {{host_esd_build_dir}}
         openssl x509 -outform der -in {{ file }} -out {{host_esd_build_dir}}/{{ file |replace(".pem", ".der") }}

{% endfor %}
{% elif env == 'prod' or env == 'uat' or env == 'stage' %}
{% for file in ['symphony-full-chain-infra1-prod-uat.pem','symphony-full-chain-infra2-prod-uat.pem'] %}
esd-images-docker-artifacts-downloaded_prod_uat_ca_downloaded_{{ file |replace(".", "_") }}:
   file.managed:
    - name: {{host_esd_build_dir}}/{{ file }}
    - source: salt://_a_binaries/certs/{{ security_symphony_ca_asset_dir }}/{{ file }}
    - user: root
    - group: root
    - mode: 640

esd-images-docker-artifacts-downloaded-prod-uat-ca-convert-der-{{ file |replace(".", "_") }}:
    cmd.run:
      - name: |
          cd {{host_esd_build_dir}}
          openssl x509 -outform der -in {{ file }} -out {{host_esd_build_dir}}/{{ file |replace(".pem", ".der") }}

{% endfor %}

{% endif -%}
