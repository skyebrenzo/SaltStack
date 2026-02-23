{% from 'common/env_vars.sls' import env %}
{% set template_dir = '/data/consul-template/templates' %}
{% set consul_rest_uri = 'http://consul-' + env + '.symphony.com:8500/v1/kv' %}
