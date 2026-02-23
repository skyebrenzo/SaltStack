{% set host = salt['grains.get']('host') %}
{% set pod_type = salt['grains.get']('pod_type') %}

{% if ('aha1' in host or '-all' in host) and pod_type == 'chat' %}

{% set start_time = salt['cmd.run']('date +"%Y_%m_%d_%H_%M_%S"') %}
{% set wenger_dir = '/data/utils' %}
{% set delta_export_folder_name = '/logs/delta_room_report_result' %}
{% set snapshot_export_folder_name = '/logs/snapshot_room_report_result' %}

create_start_notification_file:
  file.touch:
    - name: /var/log/notifications/wenger_room_report/{{ start_time }}_start
    - makedirs: true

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

generate_delta_room_report:
  cmd.run:
    - name: ./wenger.sh room-report -deltaSnapshot -exportFolder {{ wenger_dir }}{{ delta_export_folder_name }}  > /dev/null 2> {{ wenger_dir }}/logs/delta-room-report.err
    - cwd: {{ wenger_dir }}/sbin
    - output_loglevel: quiet
    - watch:
      - ensure_wenger_exec_exists

check_delta_room_report:
  cmd.run:
    - name: ls {{ wenger_dir }}{{ delta_export_folder_name }}/*.csv
    - require_in:
      - generate_delta_room_report

generate_snapshot_room_report:
  cmd.run:
    - name: ./wenger.sh room-report -currentSnapshot -exportFolder {{ wenger_dir }}{{ snapshot_export_folder_name }} > /dev/null 2> {{ wenger_dir }}/logs/snapshot-room-report.err
    - cwd: {{ wenger_dir }}/sbin
    - output_loglevel: quiet
    - watch:
      - check_delta_room_report

check_snapshot_room_report:
  cmd.run:
    - name: ls {{ wenger_dir }}{{ snapshot_export_folder_name }}
    - require:
      - generate_snapshot_room_report

sftp_upload_report:
  cmd.run:
    - name: echo 'last step to upload report'
    - watch:
      - check_snapshot_room_report

send_success_email_notification:
  cmd.run:
    - name: echo -e "subject sending email ..success ... "
    - watch:
      - sftp_upload_report

{% set stop_time = salt['cmd.run']('date +"%Y_%m_%d_%H_%M_%S"') %}
create_stop_notification_file:
  file.touch:
    - name: /var/log/notifications/wenger_room_report/{{ stop_time }}_stop
    - makedirs: true

append_results:
  cmd.run:
    - name: ls {{ wenger_dir }}{{ delta_export_folder_name }}/*.csv {{ wenger_dir }}{{ snapshot_export_folder_name }}/*.csv 2>&1 > /var/log/notifications/wenger_room_report/{{ stop_time }}_stop

{% endif %}
