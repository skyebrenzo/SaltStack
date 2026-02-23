{% from 'common/env_vars.sls' import sym_vers_major, sym_vers_minor, sym_vers_patch %}
{% from 'agent/inc.sls' import deploy_agent,agent_cert_pw,ceservice_cert_pw,deploy_agent,install_keymanager, agentservice_public_rsa, ceservice_public_rsa %}

{% set wenger_entitlement_fix = '-entitlements canUpdateAvatar' %}

{% if 'symphony-wenger' in salt['cmd.run']('rpm -qa | grep symphony-wenger') %}
{% set sym_installed_vers = salt['pkg.info_installed']('symphony-wenger.x86_64')['symphony-wenger']['version'] %}
{% set sym_vers_major = sym_installed_vers.split('.')[0] %}
{% set sym_vers_minor = sym_installed_vers.split('.')[1] %}
{% set sym_vers_patch = sym_installed_vers.split('.')[2][0] %} 
{% endif %}

{% if sym_vers_major != '' and sym_vers_minor != '' and ( (sym_vers_major|int <= 1 and sym_vers_minor|int < 61) or (sym_vers_major|int >= 20 and sym_vers_minor|int >= 13) or (sym_vers_major|int >= 20 and sym_vers_minor|int == 12 and sym_vers_patch|int >= 2) ) %}
{% set wenger_entitlement_fix = '' %}
{% endif %}

{% if install_keymanager == true %}

{% if deploy_agent %}
create_agentuser:
  cmd.run:
    - name: ./wenger.sh integration-provisioning-user -action CREATE_USER_WITH_CERT -username agentservice -accountType AGENT -displayName "Agent%20Service" -certPassword {{ agent_cert_pw }} -destCertPath /data/tomcat/certs/ {{wenger_entitlement_fix}}
    - cwd: /data/utils/sbin
    - require_in:
      - file: agentservice.p12
      - file: agentservice-cert.pem
{% if agentservice_public_rsa != '' and ceservice_public_rsa != '' %}
      - sls: agent.provision_rsa
{% endif %}

create_ceservice_user:
  cmd.run:
    - name: ./wenger.sh integration-provisioning-user -action CREATE_USER_WITH_CERT -username ceservice -accountType AGENT -displayName "Content%20Export%20Service" -certPassword {{ ceservice_cert_pw }} -destCertPath /data/tomcat/certs/ {{wenger_entitlement_fix}}
    - cwd: /data/utils/sbin
    - require_in:
      - file: ceservice.p12
      - file: ceservice-cert.pem
{% if agentservice_public_rsa != '' and ceservice_public_rsa != '' %}
      - sls: agent.provision_rsa
{% endif %}

agent_echo_deploy:
  cmd.run:
    - name: echo 'deploy_agent' {{ deploy_agent }}

agent_echo_keymanager:
  cmd.run:
    - name: echo 'install_keymanager' {{ install_keymanager }}

agentservice.p12:
  file.managed:
    - name: /data/tomcat/certs/agentservice.p12
    - source: /data/tomcat/certs/agentservice.p12
    - user: tomcat
    - group: tomcat
    - mode: 640
    - replace: False

agentservice-cert.pem:
  file.managed:
    - name: /data/tomcat/certs/agentservice-cert.pem
    - source: /data/tomcat/certs/agentservice-cert.pem
    - user: tomcat
    - group: tomcat
    - mode: 644
    - replace: False

ceservice.p12:
  file.managed:
    - name: /data/tomcat/certs/ceservice.p12
    - source: /data/tomcat/certs/ceservice.p12
    - user: tomcat
    - group: tomcat
    - mode: 640
    - replace: False

ceservice-cert.pem:
  file.managed:
    - name: /data/tomcat/certs/ceservice-cert.pem
    - source: /data/tomcat/certs/ceservice-cert.pem
    - user: tomcat
    - group: tomcat
    - mode: 644
    - replace: False

# in order to be backward compatible, we continue to deploy certs aside
# rsa keys. In addition, we double check if the rsa properties are properly set
# before the inclusion of any RSA related states
{% if agentservice_public_rsa != '' and ceservice_public_rsa != '' %}
include:
    - agent.provision_rsa
{% endif %}

/data/tomcat/atlas/symphony/env/local/atlas.properties:
  file.managed:
    - name: /data/tomcat/atlas/symphony/env/local/atlas.properties
    - template: jinja
    - makedirs: True
    - source: salt://agent/files/atlas.jinja
    - user: tomcat
    - group: tomcat
    - mode: 644
    - replace: True
{% endif %}

{% else %}
agent_install_onprem_killswitch_1:
  cmd.run:
    - name: echo 'KILLWITCH Engaged KM is onprem, we do not provision agent'
{% endif %}
