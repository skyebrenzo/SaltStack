{% from 'common/env_vars.sls' import pod_config, pod_defaults %}

## ==========================================================
## Tomcat truststore and keystore passws
## ==========================================================

{% set keystore_pw   = salt['pillar.get'](pod_defaults + ':keystore_pw:tomcat') %}
{% set keystore_pw   = salt['pillar.get'](pod_config   + ':keystore_pw:tomcat',keystore_pw) %}

{% set truststore_pw = salt['pillar.get'](pod_defaults + ':truststore_pw:tomcat') %}
{% set truststore_pw = salt['pillar.get'](pod_config   + ':truststore_pw:tomcat',truststore_pw) %}

{% set symphony_pki_wildcard   = salt['pillar.get'](pod_defaults + ':symphony_pki:wildcard', 'symphony_self_signed_wildcard_pem') %}
{% set symphony_pki_wildcard   = salt['pillar.get'](pod_config   + ':symphony_pki:wildcard', symphony_pki_wildcard) %}
