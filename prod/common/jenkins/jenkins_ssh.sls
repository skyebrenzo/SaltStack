{% from 'common/env_vars.sls' import env,user,pod_defaults,pod_config %}

{% set allow_ssh_from_jenkins = salt['pillar.get'](pod_config + ':allow_ssh_from_jenkins') %}
{% if allow_ssh_from_jenkins is not defined or allow_ssh_from_jenkins == '' %}
{% set allow_ssh_from_jenkins = salt['pillar.get'](pod_defaults + ':allow_ssh_from_jenkins', False) %}
{% endif %}

{% if allow_ssh_from_jenkins %}
common_jenkins_ssh_{{ user }}:
  ssh_auth.present:
    - user: {{ user }}
    - source: salt://_a_binaries/certs/jenkins/ssh_id_rsa.pub

{% else %}
common_jenkins_ssh_{{ user }}_remove:
  ssh_auth.absent:
    - user: {{ user }}

{% endif %}

