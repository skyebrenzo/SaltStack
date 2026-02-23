{% from 'common/env_vars.sls' import pod_defaults,pod_config %}

{% set bigtable_creds_type = salt['pillar.get'](pod_defaults + ':bigtable:creds_type', 'service_account') %}
{% set bigtable_creds_type = salt['pillar.get'](pod_config + ':bigtable:creds_type', bigtable_creds_type) %}

{% set bigtable_project_id = salt['pillar.get'](pod_defaults + ':bigtable:project_id', 'na') %}
{% set bigtable_project_id = salt['pillar.get'](pod_config + ':bigtable:project_id', bigtable_project_id) %}

{% set bigtable_private_key_id = salt['pillar.get'](pod_defaults + ':bigtable:private_key_id', 'na') %}
{% set bigtable_private_key_id = salt['pillar.get'](pod_config + ':bigtable:private_key_id', bigtable_private_key_id) %}

{% set bigtable_private_key = salt['pillar.get'](pod_defaults + ':bigtable:private_key', 'na') %}
{% set bigtable_private_key = salt['pillar.get'](pod_config + ':bigtable:private_key', bigtable_private_key) %}

{% set bigtable_client_email = salt['pillar.get'](pod_defaults + ':bigtable:client_email', 'na') %}
{% set bigtable_client_email = salt['pillar.get'](pod_config + ':bigtable:client_email', bigtable_client_email) %}

{% set bigtable_client_id = salt['pillar.get'](pod_defaults + ':bigtable:client_id', 'na') %}
{% set bigtable_client_id = salt['pillar.get'](pod_config + ':bigtable:client_id', bigtable_client_id) %}

{% set bigtable_auth_uri = salt['pillar.get'](pod_defaults + ':bigtable:auth_uri', 'https://accounts.google.com/o/oauth2/auth') %}
{% set bigtable_auth_uri = salt['pillar.get'](pod_config + ':bigtable:auth_uri', bigtable_auth_uri) %}

{% set bigtable_token_uri = salt['pillar.get'](pod_defaults + ':bigtable:token_uri', 'https://accounts.google.com/o/oauth2/token') %}
{% set bigtable_token_uri = salt['pillar.get'](pod_config + ':bigtable:token_uri', bigtable_token_uri) %}

{% set bigtable_auth_provider_x509_cert_url = salt['pillar.get'](pod_defaults + ':bigtable:auth_provider_x509_cert_url', 'https://www.googleapis.com/oauth2/v1/certs') %}
{% set bigtable_auth_provider_x509_cert_url = salt['pillar.get'](pod_config + ':bigtable:auth_provider_x509_cert_url', bigtable_auth_provider_x509_cert_url) %}

{% set bigtable_client_x509_cert_url = salt['pillar.get'](pod_defaults + ':bigtable:client_x509_cert_url', 'na') %}
{% set bigtable_client_x509_cert_url = salt['pillar.get'](pod_config + ':bigtable:client_x509_cert_url', bigtable_client_x509_cert_url) %}

