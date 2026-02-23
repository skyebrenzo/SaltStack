{#
 Description:
   - this state uploads the SoftHSM JCK file to Vault
   - this state checks and only runs if the POD installs a keymanager
   - this state checks and only runs on one Singleton node in the POD
   - we currently use the "zk_boot" grain, but should migrate over
     to using a generic "singleton_node" or "maintainance_node" grain
   - this state requires the VAULT_TOKEN to be set in the pillar
-#}
{% from 'common/env_vars.sls' import env,user,group,
                                     pod_name,pod_defaults,pod_config %}

{% set vault_rest_uri = 'https://vault-dev.symphony.com:8200/v1/secret' %}
{% set kv_hsm_uri = vault_rest_uri + '/' + env + '/pods/' + pod_name + '/hsm' %}

{% set vault_token = salt['pillar.get'](pod_defaults + ':vault_token') %}

{% set hsm_file = '/data/tomcat/config/' + pod_name + '-hsm.jck' %}
{% set json_file = 'hsm_to_vault.json' %}

{% set install_keymanager = salt['pillar.get'](pod_config + ':install_keymanager') %}
{% if install_keymanager is not defined or install_keymanager == '' %}
{% set install_keymanager = salt['pillar.get'](pod_defaults + ':install_keymanager', True) %}
{% endif %}

{% set singleton_node = salt['grains.get']('singleton_node', False) %}
{% set maintenance_node = salt['grains.get']('maintenance_node', False) %}
{% set zk_boot = salt['grains.get']('zk_boot', False) %}

{% if install_keymanager %}

{% if zk_boot or singleton_node or maintenance_node %}

symphony_hsm_to_vault_start:
  cmd.run:
    - name: echo "loading hsm to vault..."

symphony_hsm_to_vault_sh:
  file.managed:
    - name: /data/bin/hsm_to_vault.sh
    - source: salt://symphony/files/hsm_to_vault.jinja
    - user: {{ user }}
    - group: {{ group }}
    - mode: 750
    - template: jinja
    - defaults:
        pod_name: {{ pod_name }}
        vault_uri: {{ kv_hsm_uri }}
        vault_token: {{ vault_token }}

symphony_hsm_to_vault:
  cmd.run:
    - name: /data/bin/hsm_to_vault.sh {{ hsm_file }} {{ json_file }}
    - cwd: /data/tomcat/config

symphony_hsm_to_vault_cleanup:
  file.absent:
    - name: /data/bin/hsm_to_vault.sh

{% else %}
symphony_hsm_to_vault_only_one_node:
  cmd.run:
    - name: |
        echo "skipping on this node..."
        echo "this should only run on the POD's singleton or maintenance node"
        echo "(e.g. *-aha1 or *-all...)"
{% endif %}

{% else %}
symphony_hsm_to_vault_no_km:
  cmd.run:
    - name: echo "keymanager is not installed on this POD"
{% endif %}

