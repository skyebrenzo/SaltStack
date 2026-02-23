{% from 'common/env_vars.sls' import env,stype %}

{% set host = salt['grains.get']('host') %}
{% set pod_type = salt['grains.get']('pod_type') %}

{% if ( 'aha1' in host  or '-all' in host or 'aha-1' in host) and pod_type == 'chat' %}

show_env:
  cmd.run:
    - name: echo {{ env }}

setup_room_report_crontab:
  file.blockreplace:
    - name: /etc/crontab
    - marker_start: "# START generate room report -DO-NOT-EDIT-"
    - marker_end: "# END generate room report --"
    - content: |
        30 2 * * 0 root salt-call state.apply -l quiet utility.wenger saltenv={{ env }}  > /tmp/wenger_room_report.out 2>&1
    - append_if_not_found: True
    - backup: '.bak'
    - show_changes: True

{% endif %}
