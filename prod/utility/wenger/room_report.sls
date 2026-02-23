{% set host = salt['grains.get']('host') %}
{% set pod_type = salt['grains.get']('pod_type') %}

{% if ('aha1' in host or '-all' in host or 'aha-1' in host) and pod_type == 'chat' %}

{% set wenger_dir = '/data/utils' %}
{% set delta_export_folder_name = '/logs/delta_room_report_result' %}
{% set snapshot_export_folder_name = '/logs/snapshot_room_report_result' %}

ensure_wenger_exec_exists:
  file.exists:
    - name: {{ wenger_dir }}/sbin/wenger.sh
    - require_in:
      - generate_delta_room_report
      - generate_snapshot_room_report

clean_delta_export_folder::
  file.absent:
    - name: {{ wenger_dir }}{{ delta_export_folder_name }}

clean_snapshot_export_folder::
  file.absent:
    - name: {{ wenger_dir }}{{ snapshot_export_folder_name }}

{% set start_time = salt['cmd.run']('date +"%Y_%m_%d_%H_%M_%S.%3N"') %}
create_delta_start_notification_file:
  file.touch:
    - name: /var/log/notifications/wenger_room_report/{{ start_time }}_delta_start
    - makedirs: true

generate_delta_room_report:
  cmd.run:
    - name: ./wenger.sh room-report -deltaSnapshot -exportFolder {{ wenger_dir }}{{ delta_export_folder_name }}  > /dev/null 2> {{ wenger_dir }}/logs/delta-room-report.err
    - cwd: {{ wenger_dir }}/sbin
    - output_loglevel: quiet
    - watch:
      - ensure_wenger_exec_exists

{% set stop_time = salt['cmd.run']('date +"%Y_%m_%d_%H_%M_%S.%3N"') %}
create_delta_stop_notification_file:
  file.touch:
    - name: /var/log/notifications/wenger_room_report/{{ stop_time }}_delta_stop
    - makedirs: true

append_delta_results:
  cmd.run:
    - name: ls {{ wenger_dir }}{{ delta_export_folder_name }}/*.csv 2>&1 > /var/log/notifications/wenger_room_report/{{ stop_time }}_delta_stop

check_delta_room_report:
  cmd.run:
    - name: ls {{ wenger_dir }}{{ delta_export_folder_name }}/*.csv
    - require:
      - generate_delta_room_report

{% set start_time = salt['cmd.run']('date +"%Y_%m_%d_%H_%M_%S.%3N"') %}
create_snapshot_start_notification_file:
  file.touch:
    - name: /var/log/notifications/wenger_room_report/{{ start_time }}_snapshot_start
    - makedirs: true

generate_snapshot_room_report:
  cmd.run:
    - name: ./wenger.sh room-report -currentSnapshot -exportFolder {{ wenger_dir }}{{ snapshot_export_folder_name }} > /dev/null 2> {{ wenger_dir }}/logs/snapshot-room-report.err
    - cwd: {{ wenger_dir }}/sbin
    - output_loglevel: quiet
    - watch:
      - check_delta_room_report

{% set stop_time = salt['cmd.run']('date +"%Y_%m_%d_%H_%M_%S.%3N"') %}
create_snapshot_stop_notification_file:
  file.touch:
    - name: /var/log/notifications/wenger_room_report/{{ stop_time }}_snapshot_stop
    - makedirs: true

append_snapshot_results:
  cmd.run:
    - name: ls {{ wenger_dir }}{{ snapshot_export_folder_name }}/*.csv 2>&1 > /var/log/notifications/wenger_room_report/{{ stop_time }}_snapshot_stop

check_snapshot_room_report:
  cmd.run:
    - name: ls {{ wenger_dir }}{{ snapshot_export_folder_name }}
    - require:
      - generate_snapshot_room_report

send_failaure_email:
  cmd.run:
    - name: echo -e "Subject:Room Report Job failed on `hostname`\nFrom:no-reply@symphony.com\nTo:symphony-engservices@symphony.com\nCC:support_alert@symphony.com, support@symphony.com\n\nFailed to generate room report" | /sbin/sendmail -t
    - onfail:
      - cmd: check_snapshot_room_report

send_success_email:
  cmd.run:
    - name: echo -e "Subject:Room Report Job succeeded on `hostname`\nFrom:no-reply@symphony.com\nTo:symphony-engservices@symphony.com\nCC:support_alert@symphony.com\n\nSuccessfully generated room report\n\n`ls {{ wenger_dir }}{{ delta_export_folder_name }}/*.csv`\n`ls {{ wenger_dir }}{{ snapshot_export_folder_name }}/*.csv`\n" | /sbin/sendmail -t
    - watch:
      - check_snapshot_room_report

{% if host in ['gs-na-prod-chat-glb-4-ause1-aha1', 'gs-na-prod-chat-glb-4-ause1-plm-aha-1'] -%}

upload_delta_room_report:
  cmd.run:
    - name: sftp -i /root/.ssh/id_rsa_gs_upload symphllc_ftp@sfx.gs.com:/incoming  <<< 'mput {{ wenger_dir}}{{delta_export_folder_name }}/20*-delta-report.csv'
    - require:
      - check_delta_room_report

upload_snapshot_room_report:
  cmd.run:
    - name: sftp -i /root/.ssh/id_rsa_gs_upload symphllc_ftp@sfx.gs.com:/incoming  <<< 'mput {{ wenger_dir}}{{snapshot_export_folder_name }}/20*-current-report.csv'
    - require:
      - check_snapshot_room_report

wait_while_after_upload:
  cmd.run:
    - name: sleep 10

send_upload_failaure_email:
  cmd.run:
    - name: echo -e "Subject:Room Reports uploading failed from `hostname`\nFrom:no-reply@symphony.com\nTo:symphony-engservices@symphony.com\nCC:support_alert@symphony.com, support@symphony.com\n\nFailed to generate room report" | /sbin/sendmail -t
    - onfail:
      - cmd: upload_snapshot_room_report

send_upload_success_email:
  cmd.run:
    - name: echo -e "Subject:Room Reports uploading succeeded from `hostname`\nFrom:no-reply@symphony.com\nTo:symphony-engservices@symphony.com\nCC:support_alert@symphony.com\n\nSuccessfully generated room report\n\n`ls {{ wenger_dir }}{{ delta_export_folder_name }}/*.csv`\n`ls {{ wenger_dir }}{{ snapshot_export_folder_name }}/*.csv`\n" | /sbin/sendmail -t
    - watch:
      - upload_snapshot_room_report 

{% endif %}

{% endif %}
