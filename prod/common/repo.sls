{% from 'common/env_vars.sls' import env,pod_defaults,pod_config,repo_base_url %}

{#----------------------------------------------------------------------------#}
{# get repo from command line #}
{#----------------------------------------------------------------------------#}
{% set sbe_repo = salt['pillar.get']('sbe_repo') %}
{% set sfe_repo = salt['pillar.get']('sfe_repo') %}

{#----------------------------------------------------------------------------#}
{# get repo from grains #}
{#----------------------------------------------------------------------------#}
{% if sbe_repo is not defined or sbe_repo == '' %}
{% set sbe_repo = salt['grains.get']('sbe_repo') %}
{% endif %}

{% if sfe_repo is not defined or sfe_repo == '' %}
{% set sfe_repo = salt['grains.get']('sfe_repo') %}
{% endif %}

{#----------------------------------------------------------------------------#}
{# get repo from pod config #}
{#----------------------------------------------------------------------------#}
{% if sbe_repo is not defined or sbe_repo == '' %}
{% set sbe_repo = salt['pillar.get'](pod_config + ':sbe_repo') %}
{% endif %}
{% if sfe_repo is not defined or sfe_repo == '' %}
{% set sfe_repo = salt['pillar.get'](pod_config + ':sfe_repo') %}
{% endif %}

{#----------------------------------------------------------------------------#}
{# get repo from pod defaults #}
{#----------------------------------------------------------------------------#}
{% if sbe_repo is not defined or sbe_repo == '' %}
{% set sbe_repo = salt['pillar.get'](pod_defaults + ':sbe_repo') %}
{% endif %}
{% if sfe_repo is not defined or sfe_repo == '' %}
{% set sfe_repo = salt['pillar.get'](pod_defaults + ':sfe_repo') %}
{% endif %}

{#----------------------------------------------------------------------------#}
{# if sbe not set anywhere, set sbe repo based on env #}
{#----------------------------------------------------------------------------#}
{% if sbe_repo is not defined or sbe_repo == '' %}
  {% if env in ['deathstar','hyperdrive','dev'] %}
    {% set sbe_repo = 'cip-local-dev' %}
  {% elif env == 'qa' %}
    {% set sbe_repo = 'cip-local-qa' %}
  {% elif env == 'uat' %}
    {% set sbe_repo = 'sbe-local-uat' %}
  {% elif env in ['stage','prod'] %}
    {% set sbe_repo = 'sbe-local-prod' %}
  {% endif %}
{% endif %}

{#----------------------------------------------------------------------------#}
{# if sfe not set anywhere, set sfe repo to be same as sbe repo #}
{#----------------------------------------------------------------------------#}
{% if sfe_repo is not defined or sfe_repo == '' %}
{% set sfe_repo = sbe_repo %}
{% endif %}

{# clean_yum_metadata is needed when switching between different sbe/sfe repos (e.g. cip, dev, etc.) #}
{# however, it takes time to rebuild the metadata and may be contributing to load/issues #}
{# on repo.symphony.com when upgrading many instances at the same time - as seen in prod #}
{% set clean_yum_metadata = salt['pillar.get'](pod_config + ':clean_yum_metadata') %}
{% if clean_yum_metadata is not defined or clean_yum_metadata == '' %}
{% set clean_yum_metadata = salt['pillar.get'](pod_defaults + ':clean_yum_metadata', False) %}
{% endif %}

symphony_artifactory_rm:
  file.absent:
    - name: /etc/yum.repos.d/artifactory.repo

symphony_webapps_rm:
  file.absent:
    - name: /etc/yum.repos.d/symphony_webapps.repo

symphony_stackdriver_rm:
  file.absent:
    - name: /etc/yum.repos.d/symphony_services_stackdriver.repo

symphony_services:
  pkgrepo.managed:
    - humanname: Symphony Artifactory - Services
    - baseurl: {{ repo_base_url }}/artifactory/simple/services/
    - gpgcheck: 0

symphony_sbe_{{ env }}:
  pkgrepo.managed:
    - humanname: Symphony Artifactory - Backend
    - baseurl: {{ repo_base_url }}/artifactory/simple/{{ sbe_repo }}
    - gpgcheck: 0

symphony_sfe_{{ env }}:
  pkgrepo.managed:
    - humanname: Symphony Artifactory - Frontend
    - baseurl: {{ repo_base_url }}/artifactory/simple/{{ sfe_repo }}
    - gpgcheck: 0

symphony_es_monitoring_tools:
  pkgrepo.managed:
    - humanname: Symphony Artifactory - ES Monitoring
    - baseurl: {{ repo_base_url }}/artifactory/simple/es-monitoring-tools
    - gpgcheck: 0

symphony_es_monitoring_tools_perms:
  file.managed:
    - name: /etc/yum.repos.d/symphony_es_monitoring_tools.repo
    - user: root
    - group: root
    - mode: 640
    - replace: False

symphony_es_local_tools:
  pkgrepo.managed:
    - humanname: Symphony Artifactory - ES Local Tools
    - baseurl: {{ repo_base_url }}/artifactory/simple/es-local-tools
    - gpgcheck: 0

symphony_es_local_tools_perms:
  file.managed:
    - name: /etc/yum.repos.d/symphony_es_local_tools.repo
    - user: root
    - group: root
    - mode: 640
    - replace: False

symphony_services_repo_perms:
  file.managed:
    - name: /etc/yum.repos.d/symphony_services.repo
    - user: root
    - group: root
    - mode: 640
    - replace: False

symphony_sbe_repo_perms:
  file.managed:
    - name: /etc/yum.repos.d/symphony_sbe_{{ env }}.repo
    - user: root
    - group: root
    - mode: 640
    - replace: False

symphony_sfe_repo_perms:
  file.managed:
    - name: /etc/yum.repos.d/symphony_sfe_{{ env }}.repo
    - user: root
    - group: root
    - mode: 640
    - replace: False

symphony_nginx_centos_7:
  pkgrepo.managed:
    - humanname: official nginx repo
    - baseurl: http://nginx.org/packages/centos/$releasever/$basearch/
    - gpgcheck: 0

symphony_nginx_repo_perms:
  file.managed:
    - name: /etc/yum.repos.d/symphony_nginx_centos_7.repo
    - user: root
    - group: root
    - mode: 640
    - replace: False

{% if clean_yum_metadata %}
repo_clean_yum_metadata:
  cmd.run:
    - name: yum clean metadata
{% endif %}

repo_refresh_yum_cache_fast:
  cmd.run:
    - name: yum makecache fast

