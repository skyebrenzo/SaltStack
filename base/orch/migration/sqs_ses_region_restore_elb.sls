# sqs_ses_region_restore_elb.sls
# Usage:
# POD_LIST='{pod_names: ["sym-tests1-dev-chat-glb-1","test-sre09-dev-chat-glb-1"]}'
# salt-run state.orch orch.migration.sqs_ses_region_restore_elb pillar="$POD_LIST"

# Note:
# - This state intends to recover orch.migration.sqs_ses_region state ONLY.

{# Check if this running on the salt master #}
{%- set stype = salt['grains.get']('stype', 'base') %}
{%- if stype == 'salt-master' or 'salt-master' in stype %}

{# Ensure saved-data-dir directory exist for saving deregistered instance ids #}
{%- set saved_data_dir = '/tmp/sqs-ses-migration' %}
{{ saved_data_dir }}:
  file.directory:
    - user: root
    - group: root
    - dir_mode: 755
    - makedirs: True

{%- set master = salt['salt_infra.get_master']() %}
{%- set pod_names = salt['pillar.get']('pod_names', []) %}
{%- if pod_names is string %}
  {%- set pod_names = pod_names.split(',') %}
{%- endif %}
{%- set saltenv = salt['config.get']('env') %}

{%- for pod_name in pod_names %}

{# Import original pillar file #}
{%- set pod_pillar_path = '/srv/pillar/{env}/pods/{pod_name}.sls'.format(env=saltenv,pod_name=pod_name) %}
{%- import_yaml pod_pillar_path as json_data  %}

{# Ensure it's AWS pod and extract the sqssns region #}
{%- if 'provider' in json_data[pod_name] and json_data[pod_name]['provider'] =='aws' %}

{# Extract the pod region #}
{%- set pod_region = json_data[pod_name].get('region', 'us-east-1') %}
{# Extract the snssqs region #}
{%- set snssqs_region = json_data[pod_name].get('snssqs:region','us-east-1') %}

{# Only handle the broken pod made by orch.migration.sqs_ses_region state  #}
{%- if pod_region != snssqs_region %}

{# Extract aws profile used by the pod #}
{%- set pod_aws_profile = json_data[pod_name]['AWS_PROFILE'] %}

{{ pod_name }}_pod_reg_instances_with_elb:
  cmd.run:
    - name: /sbin/pod-reg-instances-with-elb -pln {{ pod_name }} -region {{ pod_region }} -profile {{ pod_aws_profile }} -saved-data-dir {{ saved_data_dir }}
    - runas: root
    - failhard: True

{%- else %}

{{ pod_name }}_sqs_ses_migration_skip:
  cmd.run:
    - name: echo "skipping:"{{ pod_name }}" sqs is already in the same region as the pod"

{%- endif %}

{%- else %}

{{ pod_name }}_not_aws_pod_sqs_ses_migration_skip:
  cmd.run:
    - name: echo "skipping:"{{ pod_name }}" is not an aws pod"

{%- endif %}

{%- endfor %}

{%- else %}

non_salt_master_sqs_ses_migration_skip:
  cmd.run:
    - name: echo "skipping:"" Please run this orch state on the salt master"

{%- endif %}