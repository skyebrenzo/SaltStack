{% from 'common/env_vars.sls' import pod_config,pod_defaults %}

{% set elastics = ['127.0.0.1'] %}
{% set elastics = salt['pillar.get'](pod_config + ':elastics', elastics) %}
{% set elastics = salt['grains.get']('elastics', elastics) %}

{% set elk_url = salt['pillar.get'](pod_defaults + ':elk_url', '127.0.0.1') %}
{% set elk_url = salt['pillar.get'](pod_config + ':elk_url', elk_url) %}
{% set elk_hosts = salt['pillar.get'](pod_config + ':services:elasticsearch', [elk_url]) %}
{% set elk_url = elk_hosts[0] %}
