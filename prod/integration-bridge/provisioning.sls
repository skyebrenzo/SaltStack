{% from 'integration-bridge/inc.sls' import eula, ib_host, ib_provision, passwords, provisioning_user %}

{% if ib_host and ib_provision %}

/home/centos/provisioning/wenger/bin_SETUP:
  cmd.run:
  {% if eula == 'PUBLIC' %}
  - name: ./data/utils/sbin/wenger.sh integration-provisioning-user -action SETUP -certPassword {{ passwords['key_store'] }} -destCertPath /data/symphony/ib/certs/ -username {{ provisioning_user }} -provisioningUserDomain symphony.com
  {% else %}
  - name: ./data/utils/sbin/wenger.sh integration-provisioning-user -action SETUP -certPassword {{ passwords['key_store'] }} -destCertPath /data/symphony/ib/certs/ -username {{ provisioning_user }}
  {% endif %}
  - cwd : /

/home/centos/provisioning/wenger/cert:
  cmd.run:
  - name: ./data/utils/sbin/wenger.sh cert-auth -keystore /data/symphony/ib/certs/root-cert.pem -storetype PEM
  - cwd: /

/opt/symphony/ib-provisioning/provisioning:
  cmd.run:
    - name: python /opt/symphony/ib-provisioning/install.py -g False -a provisioning -f /data/symphony/ib/application.yaml
    - cwd: /

/home/centos/provisioning/wenger/bin_TEARDOWN:
  cmd.run:
  - name: ./data/utils/sbin/wenger.sh integration-provisioning-user -action TEARDOWN -certPassword {{ passwords['key_store'] }} -destCertPath /data/symphony/ib/certs/ -username {{ provisioning_user }}
  - cwd : /

enable_integration_bridge_monitoring:
  grains.present:
    - name: integration-bridge_monitoring
    - value: True
    - force: True

{% endif %}
