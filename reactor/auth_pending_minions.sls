{% set build = data.get('data', {}) %}
{% set host = build.get('X-Minion', {}) %}
{% set cicd_key = build.get('X-Terraform-key', {}) %}
{% set engine_key = salt['config.get']('orchestration:key') %}
{% set salt_master = salt['config.get']('master') %}
{% set id = data.get('id', {}) %}
{#Context is: {{ show_full_context() }}#}
{% set saltenv = build['X-Salt-Env'] %}
{#{% set cicd_key = build['X-Terraform-key'] %}#}


{# Terraform servers failed to authenticate -- remove accepted key #}
{% if cicd_key == engine_key %}
{% if 'act' in build and build['act'] == 'del' and build['X-Minion'].startswith('sym') %}
minion_remove:
  wheel.key.delete:
    - match: {{ host }}
minion_rejoin:
  local.cmd.run:
    - tgt: {{ salt_master }}
    - arg:
      - ssh -o UserKnownHostsFile=/dev/null -o StrictHostKeyChecking=no "{{ host }}" 'sleep 10 && /etc/init.d/salt-minion restart'
{% endif %}

{# SYM server is sending new key -- accept this key #}
{% if 'act' in build and build['act'] == 'pend' and build['X-Minion'].startswith('sym') %}
minion_add:
  wheel.key.accept:
    - match: {{ host }}
highstate_run:
  local.state.apply:
    - tgt: {{ host }}
{% endif -%}
{% else %}
reject:
  local.cmd.run:
    - tgt: {{ salt_master }}
    - arg:
        - echo "`date`-- violation of security policy {{ id }} attempted to add minion {{ host }} -- key rejected" > /tmp/violation
{% endif -%}

