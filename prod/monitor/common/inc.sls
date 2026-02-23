{% from 'common/env_vars.sls' import env, stype, pod_defaults, pod_config -%}
{% from 'monitor/client/telegraf/templates/inc.sls' import grafana_host -%}
{# path where security information should exist on the server -#}
{% set cert_path = "salt://_a_binaries/sensu" -%}

{# --------------------------------- -#}
{# set the location of the playbooks -#}
{# --------------------------------- -#}
{% set runbook_root = "https://perzoinc.atlassian.net/wiki/display/ES/ES+Operations+-" -%}

{# jira config -#}

{% set jira_root = "https://perzoinc.atlassian.net//secure/CreateIssueDetails!init.jspa?pid=%s&issuetype=%s&%s" -%}
{% set jira_es = jira_root % ( '11601', '10300', '' ) -%}
{% set jira_ess = jira_root % ( '13701', '10300', '' ) -%}
{% set jira_esi = jira_root % ( '13702', "10402", "customfield_12802=11200&" ) -%}
{% set jira_esi_description ="customfield_12603" -%}
{% set runbook_postfix = "runbook" -%}
{% set enable_es = false -%}
{% set enable_ess = false -%}
{% set enable_esi = false -%}

{# ------------------------------------------ -#}
{# set the location of the dashboard, grafana -#}
{# ------------------------------------------ -#}
{% set grafana_root = env -%}
{% if env == 'dev' or env == 'hyperdrive' or env == 'deathstar' -%}
    {% set enable_es = true -%}
    {% set dashboard_root = "dev" -%}
    {% set grafana_root = "dev" -%}
    {% set monitoring_host = 'infra-dev-ause1-mon1' -%}
{% elif env == 'qa' %}
    {% set enable_es = true -%}
    {% set dashboard_root = "dev" -%}
    {% set monitoring_host = 'infra-qa-ause1-mon1' -%}
{% elif env == 'uat' %}
    {% set enable_ess = true -%}
    {% set enable_esi = true -%}
    {% set dashboard_root = "uat" -%}
    {% set monitoring_host = 'sym-infra-uat-ause1-mon1' -%}
{% elif env == 'stage' %}
    {% set enable_ess = true -%}
    {% set enable_esi = true -%}
    {% set dashboard_root = "prod" -%}
    {% set grafana_root = "prod" -%}
    {% set monitoring_host = 'infra-prod-ause1-mon1' -%}
{% elif env == 'prod' %}
    {% set enable_ess = true -%}
    {% set enable_esi = true -%}
    {% set dashboard_root = "prod" -%}
    {% set monitoring_host = 'infra-prod-ause1-mon1' -%}
{% else -%}
    {% set dashboard_root = "prod" -%}
    {% set monitoring_host = 'unknown_env' -%}
{% endif -%}

{% set dashboard_url = "https://dashboard-%s.symphony.com/?st1=:::pod.client:::-:::pod.group:::-" % dashboard_root -%}

{% set grafana_root = "http://grafana-%s.symphony.com:3001/" % grafana_root -%}
{% set grafana_url = "https://%s/dashboard/db/pod-metrics?var-client=:::pod.client:::&var-group=:::pod.group:::&var-instance=:::pod.instance:::&var-host=:::name:::.symphony.com" % grafana_host -%}

{% set monitoring_host = '%s.symphony.com' % monitoring_host -%}

{# if we're deploying on the actual mon host, set to localhost. #}
{% if stype == 'monitor-server' or 'monitor-server' in stype -%}
    {% set monitoring_host = '127.0.0.1' -%}
{%  endif -%}

{# --------------------------------------- -#}
{# character to add to force sort grouping -#}
{# --------------------------------------- -#}
{% set sort_prefix = "_" -%}

{% set sensu_rabbit_password = salt['pillar.get'](pod_defaults + ':sensu_pw', 'im_not_putting_the_real_password_here') -%}
{% set sensu_api_key = salt['pillar.get'](pod_defaults + ':sensu_api_pw', 'this_is_an_api_key') -%}

{% set sensu_enable= salt['pillar.get'](pod_defaults + ':sensu_enable', False ) %}
{% set sensu_enable= salt['pillar.get'](pod_config + ':sensu_enable', sensu_enable) %}

{% set telegraf_enable= salt['pillar.get'](pod_defaults + ':telegraf_enable', False ) %}
{% set telegraf_enable= salt['pillar.get'](pod_config + ':telegraf_enable', telegraf_enable ) %}
