# restore_pod_pillar.sls
# Usage:
# POD_LIST='{timestamp: "20201120-042602", pod_names: ["sym-tests1-dev-chat-glb-1","test-sre09-dev-chat-glb-1"]}'
# SALTENV=dev
# salt-call state.apply migration.sqs_ses.restore_pod_pillar saltenv=$SALTENV pillar="$POD_LIST"

{%- from 'common/env_vars.sls' import env,pod_defaults,stype %}
{%- set user  = 'centos' %}
{%- set group = 'devops' %}

{%- if stype == 'salt-master' or 'salt-master' in stype %}

{%- set timestamp = salt['pillar.get']('timestamp') %}
{%- set pod_names = salt['pillar.get']('pod_names', []) %}
{%- if pod_names is string %}
  {%- set pod_names = pod_names.split(',') %}
{%- endif %}

{%- for pod_name in pod_names %}

restore_{{ pod_name }}_pillar:
  file.copy:
    - name: /srv/pillar/{{ env }}/pods/{{ pod_name }}.sls
    - source: /srv/pillar/{{ env }}/pods/{{ pod_name }}.sls.sqs_migration.{{ timestamp }}
    - force: True
    - user: {{ user }}
    - group: {{ group }}
    - mode: 644

remove_backup_{{ pod_name }}_pillar:
  file.absent:
    - name: /srv/pillar/{{ env }}/pods/{{ pod_name }}.sls.sqs_migration.{{ timestamp }}

{%- endfor %}

{%- else %}

restore_pod_pillar_skip:
  cmd.run:
    - name: echo "skipping:"" instance is not a salt master"

{%- endif %}
