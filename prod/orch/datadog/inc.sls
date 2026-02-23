{% from 'common/env_vars.sls'           import env,hostname,domain,pod_config,pod_defaults,repo_base_url,pod_name %}
{% set datadog_enable = salt['pillar.get']('datadog:install_settings:enable', 'False') %}
{% if datadog_enable %}
{% set app_salt_key = salt['secrets.get']('pods-common/datadog')['app_salt_key'] %}
{% set api_key = salt['secrets.get']('pods-common/datadog')['api_key'] %}
{% else %}
{% set app_salt_key = '' %}
{% set api_key = '' %}
{% endif %}
{% set datadog_script = '/sbin/datadog-api-downtime.py' %}
{% set message = salt['pillar.get']('message', '') %}
{% set jira = salt['pillar.get']('jira', '') %}
{% set pod_name = salt['pillar.get']('pod_name', '') %}
{% set scope= salt['pillar.get']('scope', '') %}
{% set duration= salt['pillar.get'](pod_defaults + ':datadog_downtime_default_duration', '120' ) %}
{% set duration= salt['pillar.get']('duration', duration) %}
{% set monitor_tags= salt['pillar.get']('monitor_tags', '') %}
{% set monitor_id= salt['pillar.get']('monitor_id', '') %}
{% set downtime_id= salt['pillar.get']('downtime_id', '') %}
