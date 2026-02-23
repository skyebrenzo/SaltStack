# The script needs consul_token pillar to be passed as command line argument
# Example:
# salt <minion> state.apply agent.export_consul saltenv=dev pillar='{"consul_token": "<consul-write-token>"}'

{% from 'common/env_vars.sls' import env, pod_name, hostname, pod_defaults %}
{% from 'agent/inc.sls' import deploy_agent, atlas_properties_file, agent_cert_file, ce_cert_file %}

{% if deploy_agent %}

# Read pillar from commandline, to avioid security concern discussed in the ticket ES-8415
#{% set consul_token = salt['pillar.get'](pod_defaults + ':consul_sync_token') %}
{% set consul_token = salt['pillar.get']('consul_token') %}

{% set vanity_name = salt['pillar.get'](pod_name + ':vanity_name') %}

{% set agent_cert_url= 'certificate.agentservice.file' %}
{% set ce_cert_url = 'certificate.ceservice.file' %}
{% set session_auth_url = 'url.sessionauth' %}
{% set keymanager_auth_url = 'url.keyauth' %}
{% set agentservice_cert_password = 'certificate.agentservice.password' %}
{% set ceservice_cert_password = 'certificate.ceservice.password' %}
{% set podName = 'podName' %}
{% set agent_url = 'url.agent' %}
{% set login_url = 'url.login' %}
{% set firehose_url = 'url.firehose' %}
{% set keymanager_url = 'url.keymanager' %}
{% set pod_url = 'url.pod' %}
{% set register_url = 'url.register' %}
{% set symphony_url = 'url.symphony' %}
{% set register_endpoint = '/appstore/v1/internal/mgmt/agent/register' %}

{% set consul_server = 'https://sym-infra-' + env + '-consul.symphony.com:8080' %}
{% set base_path = consul_server + '/v1/kv/' + env + '/infra/' + pod_name  %}

check_atlas_properties_file:
  cmd.run:
    - name: ls {{ atlas_properties_file }}

check_cert_file_1:
  cmd.run:
    - name: ls {{ agent_cert_file }}.p12
    - require:
      - check_atlas_properties_file

check_convert_cert_to_pem_format_1:
  cmd.run:
    - name: AGENT_CERT_PASSWORD=$(grep 'agent.cert.password' {{ atlas_properties_file }} | cut -d'=' -f2) && openssl pkcs12 -in {{ agent_cert_file }}.p12 -out {{ agent_cert_file }}.pem -passin pass:$AGENT_CERT_PASSWORD -passout pass:$AGENT_CERT_PASSWORD

check_upload_agent_cert_1:
  cmd.run:
    - name: curl --fail -k -X PUT -T {{ agent_cert_file }}.pem {{ base_path }}/agent/{{ agent_cert_url }}?token={{consul_token }}
    - require:
      - check_cert_file_1
      - check_convert_cert_to_pem_format_1

check_cert_file_2:
  cmd.run:
    - name: ls {{ ce_cert_file }}.p12
    - require:
      - check_atlas_properties_file

check_convert_cert_to_pem_format_2:
  cmd.run:
    - name: CESERVICE_CERT_PASSWORD=$(grep 'ceservice.cert.password' {{ atlas_properties_file }} | cut -d'=' -f2) && openssl pkcs12 -in {{ ce_cert_file }}.p12 -out {{ ce_cert_file }}.pem -passin pass:$CESERVICE_CERT_PASSWORD -passout pass:$CESERVICE_CERT_PASSWORD

check_upload_ce_cert_2:
  cmd.run:
    - name: curl --fail -k -X PUT -T {{ ce_cert_file }}.pem {{ base_path }}/agent/{{ ce_cert_url }}?token={{consul_token }}
    - require:
      - check_cert_file_2
      - check_convert_cert_to_pem_format_2

check_upload_session_auth_url_3:
  cmd.run:
    - name: SESSIONAUTH_URL=$(grep 'session.auth.url' {{ atlas_properties_file }} | cut -d'=' -f2) && curl --fail -k -X PUT -d $SESSIONAUTH_URL {{ base_path }}/agent/{{ session_auth_url }}?token={{consul_token }}
    - require:
      - check_atlas_properties_file

check_upload_keymanager_auth_url_4:
  cmd.run:
    - name: KEYAUTH_URL=$(grep 'keymanager.auth.url' {{ atlas_properties_file }} | cut -d'=' -f2) && curl --fail -k -X PUT -d $KEYAUTH_URL {{ base_path }}/agent/{{ keymanager_auth_url }}?token={{consul_token }}
    - require:
      - check_atlas_properties_file

check_upload_ceservice_cert_password_5:
  cmd.run:
    - name: CESERVICE_CERT_PASSWORD=$(grep 'ceservice.cert.password' {{ atlas_properties_file }} | cut -d'=' -f2) && curl --fail -k -X PUT -d $CESERVICE_CERT_PASSWORD {{ base_path }}/agent/{{ ceservice_cert_password }}?token={{consul_token }}
    - require:
      - check_atlas_properties_file

check_upload_agent_cert_password_6:
  cmd.run:
    - name: AGENT_CERT_PASSWORD=$(grep 'agent.cert.password' {{ atlas_properties_file }} | cut -d'=' -f2) && curl --fail -k -X PUT -d $AGENT_CERT_PASSWORD {{ base_path }}/agent/{{ agentservice_cert_password }}?token={{consul_token }}
    - require:
      - check_atlas_properties_file

check_upload_vanity_name:
  cmd.run:
    - name: VANITY_NAME={{ vanity_name }} && curl --fail -k -X PUT -d $VANITY_NAME {{ base_path }}/vanity_name?token={{consul_token }}
    - require:
      - check_atlas_properties_file

check_upload_podName_7:
  cmd.run:
    - name: POD_NAME={{ vanity_name }} && curl --fail -k -X PUT -d $POD_NAME {{ base_path }}/agent/{{ podName }}?token={{consul_token }}

check_upload_agent_8:
  cmd.run:
    - name: AGENT_URL=$(grep 'agent.url' {{ atlas_properties_file }} | cut -d'=' -f2) && curl --fail -k -X PUT -d $AGENT_URL {{ base_path }}/agent/{{ agent_url }}?token={{consul_token }}
    - require:
      - check_atlas_properties_file

check_upload_firehose_9:
  cmd.run:
    - name: FIREHOSE_URL=$(grep 'firehose.url' {{ atlas_properties_file }} | cut -d'=' -f2) && curl --fail -k -X PUT -d $FIREHOSE_URL {{ base_path }}/agent/{{ firehose_url }}?token={{consul_token }}
    - require:
      - check_atlas_properties_file

check_upload_keymanager_10:
  cmd.run:
    - name: KEYMANAGER_URL=$(grep 'keymanager.url' {{ atlas_properties_file }} | cut -d'=' -f2) && curl --fail -k -X PUT -d $KEYMANAGER_URL {{ base_path }}/agent/{{ keymanager_url }}?token={{consul_token }}
    - require:
      - check_atlas_properties_file

check_upload_pod_12:
  cmd.run:
    - name: POD_URL=$(grep 'symphony.url' {{ atlas_properties_file }} | cut -d'=' -f2) && POD_URL="${POD_URL}/pod" && curl --fail -k -X PUT -d $POD_URL {{ base_path }}/agent/{{ pod_url }}?token={{consul_token }}
    - require:
      - check_atlas_properties_file

check_upload_register_13:
  cmd.run:
    - name: REGISTER_URL=$(grep 'symphony.url' {{ atlas_properties_file }} | cut -d'=' -f2) && REGISTER_URL="${REGISTER_URL}{{ register_endpoint }}" && curl --fail -k -X PUT -d $REGISTER_URL {{ base_path }}/agent/{{ register_url }}?token={{consul_token }}
    - require:
      - check_atlas_properties_file

check_upload_symphony_14:
  cmd.run:
    - name: SYMPHONY_URL=$(grep 'symphony.url' {{ atlas_properties_file }} | cut -d'=' -f2) && curl --fail -k -X PUT -d $SYMPHONY_URL {{ base_path }}/agent/{{ symphony_url }}?token={{consul_token }}
    - require:
      - check_atlas_properties_file

check_upload_agent_15:
  cmd.run:
    - name: LOGIN_URL=$(grep 'login.url' {{ atlas_properties_file }} | cut -d'=' -f2) && curl --fail -k -X PUT -d $LOGIN_URL {{ base_path }}/agent/{{ login_url }}?token={{consul_token }}
    - require:
      - check_atlas_properties_file

{% endif %}

