# _simple_bounce.sls
# MANIFEST='{this_minion: "sre7-na-uat-chat-glb-3-aeuw1-aha2", saltenv: "uat", this_id: "i-abcdefgh", this_region: "eu-west-1", this_profile: "symphony-aws-uat"}'
# salt-run state.orch orch.utils._simple_bounce pillar="$MANIFEST"

{%- set this_minion = salt['pillar.get']('this_minion', "") %}
{%- set saltenv = salt['pillar.get']('saltenv', "dev") %}
{%- set this_id = salt['pillar.get']('this_id', "") %}
{%- set this_region = salt['pillar.get']('this_region', "us-east-1") %}
{%- set this_profile = salt['pillar.get']('this_profile', "symphony-aws-dev") %}

{# Enable salt-minion start onboot #}
{{this_minion}}_enable_salt_minion_svc:
  salt.function:
    - name: service.enable
    - arg:
      - salt-minion
    - tgt: {{this_minion}}
    - tgt_type: glob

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

{# Call AWS cli to bounce the instance #}
{# Can't use AWS environment variables due to some incompatibility in QA / UAT #}
{{this_minion}}_wait_n_restart:
  cmd.run:
    - runas: root
    - names:
      - /bin/aws ec2 stop-instances --instance-ids {{this_id}} --region {{this_region}} --profile {{this_profile}}
      - /bin/aws ec2 wait instance-stopped --instance-ids {{this_id}} --region {{this_region}} --profile {{this_profile}}
      - /bin/aws ec2 start-instances --instance-ids {{this_id}} --region {{this_region}} --profile {{this_profile}}
      - /bin/aws ec2 wait instance-status-ok --instance-ids {{this_id}} --region {{this_region}} --profile {{this_profile}} --filters "Name=instance-status.status,Values=ok" "Name=system-status.status,Values=ok"

{# Probe the minion readiness with 180 times and 5 seconds interval (15 minutes) #}
{{this_minion}}_test_ping_n_fix_salt_key:
  salt.runner:
    - name: state.orchestrate
    - mods: orch.utils._test_ping_n_fix_salt_key
    - pillar:
        minion: "{{this_minion}}"
    - retry:
        attempts: 180
        until: True
        interval: 5

{# Kill all unclean jobs survived after cold restart #}
{{this_minion}}_kill_all_jobs:
  salt.function:
    - name: saltutil.kill_all_jobs
    - tgt: {{this_minion}}
    - tgt_type: glob

{# Start the minion and unmute datadog #}
{{this_minion}}_start_minion_n_unmute_datadog:
  salt.state:
    - saltenv: {{saltenv}}
    - sls:
      - pod.after_reboot
      - monitor.datadog.downtime_minion_cancel
    - tgt: {{this_minion}}
    - tgt_type: glob