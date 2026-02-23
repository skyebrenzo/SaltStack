{% from 'integration-bridge/inc.sls' import agent_host, agent_port, eula, ib_host, ib_provision, key_manager_auth_host, key_manager_auth_port,
   passwords, provisioning_user, session_manager_host, session_manager_port %}

{% if ib_host and ib_provision %}

/integration-bridge/connectivity/setup:
  cmd.run:
  {% if eula == 'PUBLIC' %}
  - name: ./data/utils/sbin/wenger.sh integration-provisioning-user -action SETUP -certPassword {{ passwords['key_store'] }} -destCertPath /data/symphony/ib/certs/ -username {{ provisioning_user }} -provisioningUserDomain symphony.com
  {% else %}
  - name: ./data/utils/sbin/wenger.sh integration-provisioning-user -action SETUP -certPassword {{ passwords['key_store'] }} -destCertPath /data/symphony/ib/certs/ -username {{ provisioning_user }}
  {% endif %}
  - cwd : /

/integration-bridge/connectivity/cert-key:
  cmd.run:
    - name: openssl pkcs12 -in /data/symphony/ib/certs/{{ provisioning_user }}.p12 -out /data/symphony/ib/certs/{{ provisioning_user }}.key.pem -nocerts -nodes -passin pass:{{ passwords['key_store'] }}
    - cwd: /

/integration-bridge/connectivity/cert-cert:
  cmd.run:
    - name: openssl pkcs12 -in /data/symphony/ib/certs/{{ provisioning_user }}.p12 -out /data/symphony/ib/certs/{{ provisioning_user }}.crt.pem -clcerts -nodes -passin pass:{{ passwords['key_store'] }}
    - cwd: /

/integration-bridge/connectivity/check:
  cmd.script:
    - source: salt://integration-bridge/bin/check_connectivity.sh
    - name: check_connectivity.sh --user-session {{ provisioning_user }} --certificate /data/symphony/ib/certs/{{ provisioning_user }}.crt.pem --private-key /data/symphony/ib/certs/{{ provisioning_user }}.key.pem --session-manager-host {{ session_manager_host }} --session-manager-port {{ session_manager_port }} --key-manager-host {{ key_manager_auth_host }} --key-manager-port {{ key_manager_auth_port }} --agent-host {{ agent_host}} --agent-port {{ agent_port}}
    - cwd: /

/integration-bridge/connectivity/teardown:
  cmd.run:
  - name: ./data/utils/sbin/wenger.sh integration-provisioning-user -action TEARDOWN -certPassword {{ passwords['key_store'] }} -destCertPath /data/symphony/ib/certs/ -username {{ provisioning_user }}
  - cwd : /

{% endif %}
