{# --------------------------------- -#}
{# set the location of the playbooks -#}
{# --------------------------------- -#}
{% set runbook_root = "https://perzoinc.atlassian.net/wiki/display/ES/ES+Operations+-" -%}
{% set runbook_postfix = "runbook" -%}

{# ------------------------------------------ -#}
{# set the location of the dashboard, grafana -#}
{# ------------------------------------------ -#}
{% if saltenv == 'dev' %}
  {% set dashboard_root = "dev" -%}
  {% set grafana_root = "infra-dev" -%}
{% elif saltenv == 'qa' %}
  {% set dashboard_root = "dev" -%}
  {% set grafana_root = "infra-qa" -%}
{% elif saltenv == 'uat' %}
  {% set dashboard_root = "uat" -%}
  {% set grafana_root = "sym-infra-uat" -%}
{% elif saltenv == 'prod' %}
  {% set dashboard_root = "prod" -%}
  {% set grafana_root = "infra-prod" -%}
{% else -%}
  {% set dashboard_root = "prod" -%}
  {% set grafana_root = "infra-prod" -%}
{% endif -%}
{% set dashboard_root = "https://dashboard-%s.symphony.com/?st1=:::pod.client:::-:::pod.group:::-" % dashboard_root -%}
{% set grafana_root = "http://%s-asus1-mon1.symphony.com:3001/" % grafana_root -%}

{# --------------------------------------- -#}
{# character to add to force sort grouping -#}
{# --------------------------------------- -#}
{% set sort_prefix = "_" -%}
