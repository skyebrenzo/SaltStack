# Keeping back dev environment workaround for targeting
#  - Grain targeting is not working well in dev enviroment
# for qa/uat/prod the targeting is handled by grain :
# https://github.com/SymphonyOSF/DevOps-Salt/pull/4436/commits/f687ef55546bb07f0806b08197751bc316736b43https://github.com/SymphonyOSF/DevOps-Salt/pull/4436/commits/f687ef55546bb07f0806b08197751bc316736b43
# for dev, it is handled by expressions, assuming all pod are well named with pod_logical_name
#
# This file is required only when SysOps want to use orch.rsa-agent manually from salt-dev1


{% set consul_server = 'https://sym-infra-' + saltenv + '-consul.symphony.com:8080' %}
{% set consul_token = salt['pillar.get']( 'pod_defaults:consul_sync_token', consul_token) %}
{% set cert_path = '/data/salt/_a_binaries/certs/agent' %}
{% set tgt_pods = salt.pillar.get('tgt_pods', {}) %}
{% set master = salt['grains.get']('master', '%s-salt1'%(saltenv)) %}
{% if master == 'localhost' %}
  {% set master = saltenv + '-salt1' %}
{% endif %}

{% for pod_host in tgt_pods %}
    {% set all_grains = salt.saltutil.runner('cache.grains', tgt='%s-*'%(pod_host), tgt_type='glob') %}
    {% set pod_host = all_grains.keys() | list %}
    {% set pod_host = pod_host[0] %}
    {% set pod_name = all_grains[pod_host].get('pod_name', {}) %}
    {% set pillar_pod = salt.saltutil.runner('pillar.show_pillar', minion=pod_host) %}
    {% set pod_vanity = pillar_pod[pod_name].get('vanity_name') %}
    {% set pod_agentservice_public_rsa = pillar_pod[pod_name].get('agent', '') %}
    {% if pod_agentservice_public_rsa != '' %}
        {% set pod_agentservice_public_rsa = pillar_pod[pod_name]['agent'].get('PublicKey.agentservice.file', '') %}
    {% endif %}
    {% set pod_agentservice_private_rsa = pillar_pod[pod_name].get('agent', '') %}
    {% if pod_agentservice_private_rsa != '' %}
        {% set pod_agentservice_private_rsa = pillar_pod[pod_name]['agent'].get('privateKey.agentservice.file', '') %}
    {% endif %}
    {% set base_path = '/' + saltenv + '/infra/' + pod_name  %}
    {% set rsa_agentkey_dir = cert_path + '/' + pod_vanity %}
    {% set rsa_agentkey_raw = rsa_agentkey_dir + '/' + pod_vanity + '_agent.key' %}
    {% set rsa_agentkey_private = rsa_agentkey_dir + '/' + pod_vanity + '_agent_private.pcks8' %}
    {% set rsa_agentkey_public = rsa_agentkey_dir + '/' + pod_vanity + '_agent_public.pem' %}

{# macro loop to geno generate unique state IDs #}
{%- macro gen_id(name) -%}
{{ name }}_{{ pod_name }}
{%- endmacro -%}

{# ### Generating keys if one of them does not exist in pillar ### #}
{% if pod_agentservice_public_rsa == '' or pod_agentservice_private_rsa == '' %}

{# Temporary files. Salt can't generate directly to the final paths #}
{% set tmp_agent_raw_file = '/tmp/rsa_agentkey_raw_' + pod_vanity + '.key' %}
{% set tmp_agentkey_private_file = '/tmp/rsa_agentkey_private_' + pod_vanity + '.pcks8' %}
{% set tmp_rsa_agentkey_public_file = '/tmp/rsa_agentkey_public_' + pod_vanity + '.pem' %}

{% set aux_raw = salt['cmd.shell']('openssl genpkey -algorithm RSA -pkeyopt rsa_keygen_bits:4096 -out ' + tmp_agent_raw_file) %}
{% set aux_private = salt['cmd.shell']('openssl pkcs8 -topk8 -in ' + tmp_agent_raw_file + ' -out ' + tmp_agentkey_private_file + ' -nocrypt') %}
{% set aux_public = salt['cmd.shell']('openssl rsa -in ' + tmp_agent_raw_file + ' -pubout -outform PEM -out ' + tmp_rsa_agentkey_public_file) %}

# run all the time to ensure permission
{{ rsa_agentkey_dir }}:
  file.directory:
    - user: root
    - group: root
    - dir_mode: 700
    - file_mode: 600
    - recurse:
      - user
      - group
      - mode
    - makedirs: True

rsa_keypar_generation_{{ rsa_agentkey_raw }}:
  file.copy:
    - name: {{ rsa_agentkey_raw }}
    - source: {{ tmp_agent_raw_file }}
    - force: True
    - user: root
    - group: root
    - mode: 600

rsa_private_generation_{{ rsa_agentkey_private }}:
  file.copy:
    - name: {{ rsa_agentkey_private }}
    - source: {{ tmp_agentkey_private_file }}
    - force: True
    - user: root
    - group: root
    - mode: 600

rsa_public_generation_{{ rsa_agentkey_public }}:
  file.copy:
    - name: {{ rsa_agentkey_public }}
    - source: {{ tmp_rsa_agentkey_public_file }}
    - force: True
    - user: root
    - group: root
    - mode: 600

{% set agent_private_str = salt['cmd.shell']('tr -d "\n" < %s' % tmp_agentkey_private_file) %}
{% set agent_public_str = salt['cmd.shell']('tr -d "\n" < %s' % tmp_rsa_agentkey_public_file) %}

{# Creating Pillar values #}
{% set keypass_pillar = gen_id('keypass_pillar') %}
{{ keypass_pillar }}:
  file.serialize:
    - name: /srv/pillar/{{saltenv}}/pods/{{pod_name}}.sls
    - formatter: yaml
    - merge_if_exists: True
    - create: False
    - backup: /srv/pillar/{{saltenv}}/pods/{{pod_name}}_sls_backup
    - serializer_opts:
      - explicit_start: True
      - default_flow_style: False
      - indent: 2
    - dataset:
        {{ pod_name }}:
          agent:
            # Using the same private key for ce / agent on purpose
            # can be different if needed
            privateKey.agentservice.file: '{{ agent_private_str }}'
            privateKey.ceservice.file: '{{ agent_private_str }}'
            PublicKey.agentservice.file: '{{ agent_public_str }}'
            PublicKey.ceservice.file: '{{ agent_public_str }}'
    - reload_pillar: True

{# Case pod_agentservice_public_rsa and pod_agentservice_private_rsa are in Pod pillar #}
{% else %}

{% set agent_private_str = pod_agentservice_private_rsa %}
{% set agent_public_str = pod_agentservice_public_rsa %}

{% endif %}

# WARNING these consul keys are not consumed by agent under version 1.56.0
# you MUST update agent microservice (>= 1.56.0) in order to exploit RSA fonctionnality
{% set consul_store = gen_id('consul_store') %}
{% set consul_map = { 'agent/privateKey.agentservice.file': agent_private_str, 'agent/privateKey.ceservice.file': agent_private_str} %}
{% for x,y in consul_map.items() %}
{{ consul_store }}_{{ loop.index}}:
  module.run:
    - name: consul.put
    - consul_url: "{{ consul_server}}"
    - token: {{ consul_token}}
    - value: {{y|yaml_dquote}}
    - key: "{{ base_path }}/{{ x }}"
{% endfor %}

# export_consul.sls imported per legacy purpose. it will be nice to move
# the code on the master side with consul module
remote_config_{{pod_name}}:
  salt.state:
    - tgt: 'E@{{ pod_name }}-* and G@stype:tomcat'
    - tgt_type: compound
    - sls:
      - agent
      - agent.export_consul
    - saltenv: {{ saltenv }}
    - pillar: { "consul_token": {{ consul_token }} }

{% endfor %}
