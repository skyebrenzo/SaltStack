{% set host = salt['grains.get']('host') %}
{% set jira = salt['pillar.get']('jira', 'ESI-0000') %}

{% set now = salt['cmd.run']('date +"%m-%d-%Y_%H-%M"') %}
{% set tomcat_pid = salt['cmd.run']("ps -fu tomcat | egrep -e 'java\s+-server' | awk '{print $2}' ") %}

test_jira_pillar::
  cmd.run:
    - name: echo "jira is:"{{ jira }}

{% if tomcat_pid|int %}

check_gdb_package:
  pkg.installed:
    - pkgs:
      - gdb

/data/tomcat/temp/{{ now }}:
   file.directory:
     - user: root
     - group: root
     - dir_mode: 755
     - makedirs: True

compose_gdb_commands:
  cmd.run:
    - name: printf "gcore /data/tomcat/temp/{{ now }}/tomcat.core\ndetach\nquit\n"  > /data/tomcat/temp/{{ now }}/gdb_commands

attach_tomcat_to_gdb::
  cmd.run:
    - name: gdb -pid={{ tomcat_pid }} --command=/data/tomcat/temp/{{ now }}/gdb_commands > /dev/null

thread_dump_from_core:
  cmd.run:
    - name: /usr/java/latest/bin/jstack -J-d64 /usr/java/latest/bin/java tomcat.core > {{ host }}_{{ jira }}-threaddump.txt
    - cwd: /data/tomcat/temp/{{ now }}

toss_thread_dump:
  cmd.run:
    - name: toss {{ host }}_{{ jira }}-threaddump.txt
    - cwd: /data/tomcat/temp/{{ now }}

heap_dump_from_core:
  cmd.run:
    - name: /usr/java/latest/bin/jmap -dump:format=b,file=jvm.hprof /usr/java/latest/bin/java tomcat.core
    - cwd: /data/tomcat/temp/{{ now }}

rename_heap_dump:
  cmd.run:
    - name: mv jvm.hprof {{ host }}_{{ jira }}-headpdump.hprof
    - cwd: /data/tomcat/temp/{{ now }}

toss_heap_dump:
  cmd.run:
    - name: toss {{ host }}_{{ jira }}-headpdump.hprof
    - cwd: /data/tomcat/temp/{{ now }}

clean_tomact_core:
  cmd.run:
    - name: rm -f tomcat.core
    - cwd: /data/tomcat/temp/{{ now }}

clean_thread_dump:
  cmd.run:
    - name: rm -f {{ host }}_{{ jira }}-threaddump.txt*
    - cwd: /data/tomcat/temp/{{ now }}

clean_heap_dump:
  cmd.run:
    - name: rm -f {{ host }}_{{ jira }}-headpdump.hprof*
    - cwd: /data/tomcat/temp/{{ now }}

{% else %}
tomcat_not_running:
  cmd.run:
    - name: echo "tomcat is not running ..."

{% endif %}
