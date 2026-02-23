# snapshot_minion_helper.sls
# Usage:
# MANIFEST='{minion: "jpm-na-uat-chat-glb-3-ause1-hbs1", path: "/dev/xvdf"}'
# salt-run state.orch orch.utils.snapshot_minion_helper pillar="$MANIFEST"

{# Check if this running on the salt master #}
{%- set stype = salt['grains.get']('stype', 'base') %}
{%- if stype == 'salt-master' or 'salt-master' in stype %}

{# Check if this running on AWS #}
{%- set _cloud_provider = salt.file.read('/sys/class/dmi/id/bios_version').lower().strip() %}
{%- set _cloud_provider2 = salt.file.read('/sys/class/dmi/id/bios_vendor').lower().strip() %}
{%- if 'amazon' in _cloud_provider or 'amazon' in _cloud_provider2 %}

{%- set master = salt['salt_infra.get_master']() %}
{%- set this_minion = salt['pillar.get']('minion', []) %}
{%- set path = salt['pillar.get']('path', '/dev/xvdf') %}
{%- set saltenv = salt['config.get']('env') %}

{# Get minion's grain #}
{%- set m_grain  = salt["saltutil.cmd"](this_minion, "grains.items")[this_minion]['ret'] %}

{# Probe AWS instance id #}
{%- set this_id = m_grain['ec2']['instance_id'] %}

{# Probe AWS instance region #}
{%- set this_region = m_grain['ec2']['region'] %}

{# Probe pod name #}
{%- set pod_name = m_grain['pod_name'] %}

{# Import minion pillar file #}
{%- set pod_pillar_path = '/srv/pillar/'~saltenv~'/pods/'~pod_name~'.sls' %}
{%- import_yaml pod_pillar_path as minion_pillar_data  %}

{# Probe AWS profile #}
{%- set this_profile = minion_pillar_data[pod_name]['AWS_PROFILE'] %}

{%- set this_cmd = '/bin/aws ec2 describe-instances --instance-ids '~this_id~' --region '~this_region~' --profile '~this_profile~' --query "Reservations[*].Instances[*].BlockDeviceMappings[?DeviceName==\''~path~'\'].Ebs.VolumeId[][][]" --output text' %}

{# Probe volume id #}
{%- set volume_id = salt['cmd.shell'](this_cmd) %}

{# Mute datadog and stop minion #}
{{this_minion}}_mute_datadog_n_stop_minion:
  salt.state:
    - saltenv: {{saltenv}}
    - sls:
      - monitor.datadog.downtime_minion_1h
      - pod.stop_node
      - pod.force_stop
    - tgt: {{this_minion}}
    - tgt_type: glob

{# Stop instance -> snapshot -> start instance #}
{{this_minion}}_stop_snapshot_start:
  cmd.run:
    - runas: root
    - names:
      - /bin/aws ec2 stop-instances --instance-ids {{this_id}} --region {{this_region}} --profile {{this_profile}}
      - /bin/aws ec2 wait instance-stopped --instance-ids {{this_id}} --region {{this_region}} --profile {{this_profile}}
      - /bin/aws ec2 create-snapshot --volume-id {{volume_id}} --description '{{this_minion}} {{path}} snapshot' --region {{this_region}} --profile {{this_profile}}
      - /bin/aws ec2 start-instances --instance-ids {{this_id}} --region {{this_region}} --profile {{this_profile}}
      - /bin/aws ec2 wait instance-status-ok --instance-ids {{this_id}} --region {{this_region}} --profile {{this_profile}} --filters "Name=instance-status.status,Values=ok" "Name=system-status.status,Values=ok"

{# Start the minion and unmute datadog #}
{{this_minion}}_start_minion_n_unmute_datadog:
  salt.state:
    - saltenv: {{saltenv}}
    - sls:
      - pod.after_reboot
      - monitor.datadog.downtime_minion_cancel
    - tgt: {{this_minion}}
    - tgt_type: glob

{%- else %}

{{this_minion}}_non_aws_skip:
  cmd.run:
    - name: echo "skipping:"" This orch state is AWS only."

{%- endif %} # cloud_provider = 'aws'

{%- else %}

{{this_minion}}_non_salt_master_snapshot_minions_skip:
  cmd.run:
    - name: echo "skipping:"" Please run this orch state on the salt master"

{%- endif %} # stype == 'salt-master'
