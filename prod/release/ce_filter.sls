{% from 'common/env_vars.sls' import old_pod,stype %}

{% set user = 'centos' %}
{% set group = 'centos' %}
{% set utils_dir = '/data/utils' %}
{% set sbin_dir = '/data/utils/sbin' %}
{% set ce_filter_dir = '/data/utils/ce_filter' %}
{% set allClients_file = 'allClients.csv' %}

{% if (old_pod == 'prod') and (stype == 'sftp' or 'sftp' in stype) %} #}

release_ce_filter_starting:
  cmd.run:
    - name: echo "Starting..."

release_ce_filter_allClients.csv:
  file.managed:
    - name: {{ sbin_dir }}/{{ allClients_file }}
    - source: salt://release/files/{{ allClients_file }}
    - mode: 755
    - user: {{ user }}
    - group: {{ group }}

release_ce_filter_ce_filter_dir:
  file.directory:
    - name: {{ ce_filter_dir }}
    - mode: 755
    - user: {{ user }}
    - group: {{ group }}

release_ce_filter_ce_filter_files:
  file.recurse:
    - name: {{ ce_filter_dir }}
    - source: salt://release/files/ce_filter
    - dir_mode: 755
    - file_mode: 755
    - user: {{ user }}
    - group: {{ group }}

release_ce_filter_crontab:
  file.blockreplace:
    - name: /etc/crontab
    - marker_start: "# START managed zone: ce_filter job -DO-NOT-EDIT-"
    - marker_end: "# END managed zone: ce_filter job --"
    - content: |
        #1 0 * * * cd {{ sbin_dir }}; startTime=$(date --d yesterday "+\%d-\%^h-\%Y"); endTime=$(date "+\%d-\%^h-\%Y"); sudo ./CECSFilter.sh -startTime $startTime -endTime $endTime &> /tmp/ce_filtering.log;
    - append_if_not_found: True
    - backup: '.bak'
    - show_changes: True

release_ce_filter_stopping:
  cmd.run:
    - name: echo stopping...

{% endif %} #}


