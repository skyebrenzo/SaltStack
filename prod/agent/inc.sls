{% from 'common/env_vars.sls' import hostname_prefix,domain,pod_defaults, pod_config, stype, allinone_ha %}

{% set vanity_name      = salt['pillar.get'](pod_defaults + ':vanity_name', '') %}
{% set vanity_name      = salt['pillar.get'](pod_config   + ':vanity_name', vanity_name) %}
{% set hostname         = salt['grains.get']('localhost') %}

{% set pod_host         = salt['pillar.get'](pod_defaults + ':agent:pod:host', vanity_name + '.symphony.com') %}
{% set pod_host         = salt['pillar.get'](pod_config   + ':agent:pod:host', pod_host) %}

{% set pod_port         = salt['pillar.get'](pod_defaults + ':agent:pod:port', 443) %}
{% set pod_port         = salt['pillar.get'](pod_config   + ':agent:pod:port', pod_port) %}

{% set agent_host       = salt['pillar.get'](pod_defaults + ':agent:url:host', vanity_name + '.symphony.com') %}
{% set agent_host       = salt['pillar.get'](pod_config   + ':agent:url:host', agent_host) %}

{% set agent_port       = salt['pillar.get'](pod_defaults + ':agent:url:port', 443) %}
{% set agent_port       = salt['pillar.get'](pod_config   + ':agent:url:port', agent_port) %}

{% set sessionauth_host = vanity_name + '-api' + '.symphony.com' -%}
{% set sessionauth_host = salt['pillar.get'](pod_config + ':agent:sessionauth:host', sessionauth_host) %}

{% set sessionauth_port = salt['pillar.get'](pod_defaults + ':agent:sessionauth:port', 8444) %}
{% set sessionauth_port = salt['pillar.get'](pod_config   + ':agent:sessionauth:port', sessionauth_port) %}

{% set key_manager_host = salt['pillar.get'](pod_defaults + ':agent:key_manager:host', vanity_name + '.symphony.com') %}
{% set key_manager_host = salt['pillar.get'](pod_config   + ':agent:key_manager:host', key_manager_host) %}

{% set key_manager_port = salt['pillar.get'](pod_defaults + ':agent:key_manager:port', 443) %}
{% set key_manager_port = salt['pillar.get'](pod_config   + ':agent:key_manager:port', key_manager_port) %}

{% set keyauth_host     = vanity_name + '-api' + '.symphony.com' -%}
{% set keyauth_host     = salt['pillar.get'](pod_config + ':agent:keyauth:host', keyauth_host) %}

{% set keyauth_port     = salt['pillar.get'](pod_defaults + ':agent:keyauth:port', 8444) %}
{% set keyauth_port     = salt['pillar.get'](pod_config   + ':agent:keyauth:port', keyauth_port) %}

{% set agent_cert_pw    = salt['pillar.get'](pod_defaults + ':agent:agent_cert_pw') %}
{% set agent_cert_pw    = salt['pillar.get'](pod_config   + ':agent:agent_cert_pw', agent_cert_pw) %}

{% set ceservice_cert_pw= salt['pillar.get'](pod_defaults + ':agent:ceservice_cert_pw') %}
{% set ceservice_cert_pw= salt['pillar.get'](pod_config   + ':agent:ceservice_cert_pw', ceservice_cert_pw) %}

{% set atlas_properties_file = '/data/tomcat/atlas/symphony/env/local/atlas.properties' %}
{% set agent_cert_file = '/data/tomcat/certs/agentservice' %}
{% set ce_cert_file = '/data/tomcat/certs/ceservice' %}

{% set deploy_agent = False %}

# by default, we always install keymanager oncloud, so do the agent.
{% set install_keymanager = salt['pillar.get'](pod_defaults + ':install_keymanager', True) %}
{% set install_keymanager = salt['pillar.get'](pod_config + ':install_keymanager', install_keymanager) %}

## Pls. pls. we need to use a service discovery service instead of hard-coding
## services to hosts pls. for the love of the angels - CF
{% if allinone_ha %}
    {% set default_ib_remediation_host = salt['grains.get']('default_ib_remediation_host', hostname_prefix + "-aha2." + domain) -%}
    {% set default_agent_api_host      = salt['grains.get']('default_ib_remediation_host', hostname_prefix + "-aha2." + domain) -%}
{% else %}
    {% set default_ib_remediation_host = hostname -%}
    {% set default_agent_api_host      = hostname -%}
{% endif %}

## if default_ib_remediation_host is not set...and the value is not in the pillar...let the state fail
{% set remediation_host            = salt ['pillar.get'](pod_config   + ':remediation_host', default_ib_remediation_host) -%}
{% set agent_api_host              = salt ['pillar.get'](pod_config   + ':remediation_host', default_agent_api_host) -%}

{% set is_tomcat = (stype == 'tomcat' or 'tomcat' in stype) %}

{% set mongo_exe = '/opt/mongo/bin/mongo maestro --ssl --sslAllowInvalidCertificates --quiet' %}
{% set mongo_master = salt['cmd.shell']('%s --eval "db.isMaster().primary" | grep 27017' %(mongo_exe)) %}

## This will work only for 1x1 and 1x3 Pods
{% if (hostname + '.' + domain + ':27017') == mongo_master  %}
    {% set deploy_agent = True %}
{% endif %}

{% if (hostname + ':27017') == mongo_master %}
    {% set deploy_agent = True %}
{% endif %}

{% set mds_active = salt['pillar.get'](pod_defaults + ':mds_active', False ) %}
{% set mds_active = salt['pillar.get'](pod_config   + ':mds_active', mds_active ) %}
{% set agentservice_public_rsa = salt['pillar.get'](pod_defaults + ':agent:PublicKey.agentservice.file', '') %}
{% set agentservice_public_rsa = salt['pillar.get'](pod_config + ':agent:PublicKey.agentservice.file', agentservice_public_rsa) %}
{% set ceservice_public_rsa = salt['pillar.get'](pod_defaults + ':agent:PublicKey.ceservice.file', '') %}
{% set ceservice_public_rsa = salt['pillar.get'](pod_config + ':agent:PublicKey.ceservice.file', ceservice_public_rsa) %}

agent_echo1:
  cmd.run:
    - name: echo 'remediation_host' {{ remediation_host }}

agent_echo2:
  cmd.run:
    - name: echo 'agent_api_host' {{ agent_api_host }}

agent_echo3:
  cmd.run:
    - name: echo 'hostname' {{ hostname }}

agent_echo4:
  cmd.run:
    - name: echo 'deploy_agent' {{ deploy_agent }}

