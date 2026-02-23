# ===================================================================================
# Define package versions
# ===================================================================================

# ===================================================================================
# Pull in some global defauls...this needs to get cleaned up...pod name should be
# pulled out into a smaller module.
# ===================================================================================
{% from 'common/env_vars.sls' import pod_config, pod_defaults %}

# ===================================================================================
# Centos
# ===================================================================================
{% set centos_version = salt['pillar.get'](pod_defaults + ':base:centos_version', '7') %}

# ===================================================================================
# Salt
# https://repo.saltstack.com/2017.7.html#rhel
# ===================================================================================
{% set salt_repo_releasever = salt['pillar.get'](pod_defaults + ':salt:repo_releasever', '7') %}
{% set salt_repo_releasever = salt['pillar.get'](pod_config   + ':salt:repo_releasever', salt_repo_releasever) %}

{% set salt_repo_version    = salt['pillar.get'](pod_defaults + ':salt:repo_version', '2017.7') %}
{% set salt_repo_version    = salt['pillar.get'](pod_config   + ':salt:repo_version', salt_repo_version) %}

{% set salt_repo_name       = 'saltstack_' + salt_repo_releasever + '_' + salt_repo_version %}

{% set salt_minion_version = salt['pillar.get'](pod_defaults + ':salt:minion_version', '2017.7.5-1.el7') %}
{% set salt_minion_version = salt['pillar.get'](pod_config   + ':salt:minion_version', salt_minion_version) %}

{% set salt_master_version = salt['pillar.get'](pod_defaults + ':salt:master_version', '2017.7.5-1.el7') %}
{% set salt_master_version = salt['pillar.get'](pod_config   + ':salt:master_version', salt_master_version) %}

# ===================================================================================
# Terraform
# ===================================================================================
{% set terraform_version = salt['pillar.get'](pod_defaults + ':terraform_version', '0.11.7') %}
{% set terraform_version = salt['pillar.get'](pod_config   + ':terraform_version', terraform_version) %}

# ===================================================================================
# Docker
# https://docs.docker.com/compose/compose-file/compose-versioning/#version-1-to-2x
# ===================================================================================
{% set docker_engine_version   = '17.05.0.ce-1.el7.centos' %}
{% set docker_package_name     = 'docker-engine' %}

{% set docker_engine_version   = '3:19.03.1-3.el7' %}
{% set docker_package_name     = 'docker-ce' %}

{% set docker_engine_repo_name = 'docker_engine_repo_'+centos_version %}

