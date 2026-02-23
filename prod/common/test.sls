{% from 'common/env_vars.sls' import env, hostname, domain, old_pod, pod_region, public_pod,
                                     pod_name, pod_region, pod_defaults, pod_config, client_short,
                                     hostname_vers, hostname_prefix, public_pod, symphony_vers %}
{% from 'symphony/vers.sls' import sbe_vers, sfe_admin_vers, sfe_login_vers, sfe_client_vers %}
{% from 'symphony/rpms.sls' import all_webapps_list %}

{% set pillar_env = salt['pillar.get']('env', '') %}
{% set grains_env = salt['grains.get']('env', '') %}

{% set pod_id = salt['pillar.get'](pod_config + ':pod_id') %}

{% set new_pod_id = salt['pillar.get'](pod_config + ':pod_id') %}

{% set legacy_s3_bucket = salt['pillar.get'](pod_config + ':legacy_s3_bucket') %}
{% set vpc = salt['pillar.get'](pod_config + ':VPC') %}
{% set sg_salt = salt['pillar.get'](pod_config + ':SECURITY_GROUPS:allow-ssh-salt:SGRP_ID') %}

{% from 'common/provider_vmargs.sls' import provider_vmargs %}

common_test_starting:
  cmd.run:
    - name: "echo starting..."

common_test_hostname:
  cmd.run:
    - name: echo "hostname.domain:"" {{ hostname }}.{{ domain }}"

common_test_env:
  cmd.run:
    - name: echo "env:"" {{ env }}"

common_test_pillar_env:
  cmd.run:
    - name: echo "pillar_env:"" {{ pillar_env }}"

common_test_grains_env:
  cmd.run:
    - name: echo "grains_env:"" {{ grains_env }}"

common_test_old_pod:
  cmd.run:
    - name: echo "old_pod:"" {{ old_pod }}"

common_test_pod_name:
  cmd.run:
    - name: echo "pod_name:"" {{ pod_name }}"

common_test_pod_region:
  cmd.run:
    - name: echo "pod_region:"" {{ pod_region }}"

common_test_pod_id:
  cmd.run:
    - name: echo "pod_id:"" {{ pod_id }}"

common_test_all_webapps_list:
  cmd.run:
    - name: echo "all_webapps_list:"" {{ all_webapps_list }}"

common_test_symphony_vers:
  cmd.run:
    - name: echo "symphony_vers:"" {{ symphony_vers }}"

common_test_sbe_vers:
  cmd.run:
    - name: echo "sbe_vers:"" {{ sbe_vers }}"

common_test_sfe_admin_vers:
  cmd.run:
    - name: echo "sfe_admin_vers:"" {{ sfe_admin_vers }}"

common_test_sfe_login_vers:
  cmd.run:
    - name: echo "sfe_login_vers:"" {{ sfe_login_vers }}"

common_test_sfe_client_vers:
  cmd.run:
    - name: echo "sfe_client_vers:"" {{ sfe_client_vers }}"

common_test_public_pod:
  cmd.run:
    - name: echo "public_pod:"" {{ public_pod }}"

common_test_pod_defaults:
  cmd.run:
    - name: echo "pod_defaults:"" {{ pod_defaults }}"

common_test_pod_config:
  cmd.run:
    - name: echo "pod_config:"" {{ pod_config }}"

common_test_new_pod_id:
  cmd.run:
    - name: echo "new_pod_id:"" {{ new_pod_id }}"

common_test_legacy_s3_bucket:
  cmd.run:
    - name: echo "legacy_s3_bucket:"" {{ legacy_s3_bucket }}"

common_test_vpc:
  cmd.run:
    - name: echo "vpc:"" {{ vpc }}"

common_test_sg_salt:
  cmd.run:
    - name: echo "sg_salt:"" {{ sg_salt }}"

common_test_client_short:
  cmd.run:
    - name: echo "client_short:"" {{ client_short }}"

common_test_hostname_prefix:
  cmd.run:
    - name: echo "hostname_prefix:"" {{ hostname_prefix }}"

common_test_hostname_vers:
  cmd.run:
    - name: echo "hostname_vers:"" {{ hostname_vers }}"

common_test_provider_vmargs:
  cmd.run:
    - name: echo "provider_vmargs:"" {{ provider_vmargs }}"

#
#
#test_increment_vpc_cidr:
#  module.run:
#    - name: sym_utils.increment_vpc_cidr

common_test_stopping:
  cmd.run:
    - name: "echo stopping..."

