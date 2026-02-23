{% from 'common/env_vars.sls' import repo_base_url,env,pod_region,pod_defaults,pod_config,hostname,domain %}

{% set dir_repo = salt['pillar.get'](pod_defaults + ':dir_repo') %}
{% set dir_repo = salt['pillar.get'](pod_config + ':dir_repo', dir_repo) %}
{% set dir_repo = salt['grains.get']('dir_repo', dir_repo) %}
{% set dir_repo = salt['pillar.get']('dir_repo', dir_repo) %}

{% if dir_repo is not defined or dir_repo == '' or dir_repo == None %}
{%   if env == 'deathstar' or env == 'hyperdrive' %}
{%     set dir_repo = 'dir-local-dev' %}
{%   else %}
{%     set dir_repo = 'dir-local-' + env %}
{%   endif %}
{% endif %}


ensemble_common_repo_symphony_dir_{{ env }}:
  pkgrepo.managed:
    - name: symphony_dir_{{ env }}
    - humanname: Symphony Artifactory
    - baseurl: {{ repo_base_url }}/artifactory/simple/{{ dir_repo }}
    - gpgcheck: 0


ensemble_common_repo_yum_clean_all:
  cmd.run:
    - name: yum clean all
    - onchanges:
      - pkgrepo: symphony_dir_{{ env }}
