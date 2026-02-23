{# Set Hbase TTL on a minion #}
{% set ttl = pillar.get('ttl','') %}
{% set ess = pillar.get('ess','') %}
{% set now = pillar.get('now') %}

{% if ess != '' and ttl != '' %}

include:
  - hadoop.hbcmd

hbase_script_patch:
  file.replace:
    - name: "/opt/hbase/bin/hbase"
    - pattern: "    #! /usr/bin/env bash"
    - repl: "#! /usr/bin/env bash"
    - show_changes: True

{% set current_path = salt['environ.get']('PATH', '/bin:/usr/bin') %}
{% set now = salt['cmd.run']('date +%Y-%m-%d-%H%M') %}

hbase_backup_show_args:
  cmd.run:
    - name: "echo TTL: {{ ttl }} / ESS: {{ ess }} / now: {{ now }}"

hbase_backup:
  cmd.run:
    - name: "/data/bin/hbcmd.py snapshots --snapshot-tables --namespace default --suffix {{ now }}_{{ ess }}"
    - cwd: "/opt/hbase"
    - runas: "hbase"
    - env:
      - PATH: {{ [current_path, '/opt/hbase/bin']|join(':') }}

{# Soo sad we have to use an expect script to set TTL :-( #}
install_expect:
  pkg.installed:
    - name: "expect"

copy_expect_script:
  file.managed:
    - name: "/data/bin/expect_ltc.sh"
    - source: "salt://orch/datapurge/files/expect_ltc.sh"
    - user: hbase
    - group: hbase
    - mode: 755

hbase_set_ttl:
  cmd.run:
    - name: "/data/bin/expect_ltc.sh {{ ttl }}"
    - cwd: "/opt/hbase"
    - runas: hbase

{% else %}
fail_prerequisites_not_met:
  test.fail_without_changes:
    - name: Please provide an ESS and TTL to launch this state, cannot proceed without it
{% endif %}