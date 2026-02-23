{% from 'common/env_vars.sls' import pod_name,user,group,pod_defaults,stype %}
{% set wenger_dir = '/data/utils/wenger' %}
{% set wenger_file = 'wenger.tar.gz' %}
{% set keystore_pw = salt['pillar.get']('pod_defaults:keystore_pw:tomcat') %}
{% set truststore_pw = salt['pillar.get']('pod_defaults:truststore_pw:tomcat') %}


{% if stype == 'hmaster' or 'hmaster' in stype %}

hbase_integrity_check_copy_wenger_file:
  file.managed:
    - name: {{ wenger_dir }}/{{ wenger_file }}
    - source: salt://_a_binaries/hbase_integrity_check/{{ wenger_file }}
    - user: {{ user }}
    - group: {{ group }}
    - mode: 755
    - show_diff: False
    - makedirs: True
    - backup: False
    - defaults:
        KEYSTORE_PASS_REPLACEME: {{ keystore_pw }}
        TRUSTSTORE_PASS_REPLACEME: {{ truststore_pw }}

hbase_integrity_check_unzip_wenger_file:
  cmd.run:
    - name: tar -zxvf {{ wenger_dir }}/{{ wenger_file }} -C {{ wenger_dir }}

hbase_integrity_check_replace_keystore_pw:
  file.replace:
    - name: {{ wenger_dir }}/sbin/wenger.sh
    - pattern: KEYSTORE_PASS="Grea8Day4Symphony!"
    - repl: KEYSTORE_PASS="{{ keystore_pw }}"
    - backup: False
    - show_changes: False

hbase_integrity_check_replace_truststore_pw:
  file.replace:
    - name: {{ wenger_dir }}/sbin/wenger.sh
    - pattern: TRUSTSTORE_PASS="Grea8Day4Symphony!"
    - repl: TRUSTSTORE_PASS="{{ truststore_pw }}"
    - backup: False
    - show_changes: False

hbase_integrity_check_run_wenger:
  cmd.run:
    - name: sh {{ wenger_dir }}/sbin/wenger.sh hbase-integrity-check
    - runas: root

hbase_integrity_check_remove_wenger_dir:
  cmd.run:
    - name: rm -rf {{ wenger_dir }}
    - runas: root

{% else %}
hbase_integrity_check_not_hmaster:
  cmd.run:
    - name: echo "This instance is not an hmaster."

{% endif %}
