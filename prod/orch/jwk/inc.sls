{% from 'common/env_vars.sls' import pod_defaults, pod_config %}
{% set consul_server = 'https://sym-infra-' + saltenv + '-consul.symphony.com:8080' %}
{% set consul_token = salt['pillar.get']( 'pod_defaults:consul_sync_token', 'none') %}
{% set consul_path = '/' + saltenv + '/default/idm/envJwtPublicKeySet' %}
{% set master = salt['grains.get']('master', '%s-salt1'%(saltenv)) %}
{% if master == 'localhost' %}
  {% set master = saltenv + '-salt1' %}
{% endif %}
{% set vault_secret_base_path = 'pods-common/JWT' %}
{% set pillar_default_file = '/srv/pillar/'+ saltenv +'/pods/pod_defaults.sls' %}
# waiting for https://perzoinc.atlassian.net/browse/WAR-3727 in order to install it from artifactory
# by the meantime, we copy this tool manually on all salt masters
# compile instructions : https://perzoinc.atlassian.net/wiki/spaces/~259607721/pages/617611519/JWK+Generator
{% set generator_bin = '/usr/local/lib/json-web-key-generator-0.8-SNAPSHOT-jar-with-dependencies.jar' %}
{% set jwk_script = '/srv/bin/jwt-common-vault.sh' %}