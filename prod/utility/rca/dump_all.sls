{% set host = salt['grains.get']('host') %}
{% set jira = salt['pillar.get']('JIRA', 'ESI-0000') %}

{% set now = salt['cmd.run']('date +"%Y_%m_%d-%H-%M"') %}
{% set tomcat_pid = salt['cmd.run']("ps -fu tomcat | egrep -e 'java\s+-server' | awk '{print $2}' ") %}

display_jira:
  cmd.run:
    - name: echo "jira no:"{{ jira }}

display_dump_time:
  cmd.run:
    - name: echo "dump time:"{{ now }}

display_tomcat_pid:
  cmd.run:
    - name: echo "tomcat pid is:"{{ tomcat_pid }}

{% if tomcat_pid|int %}

good_tomcat_running:
  cmd.run:
    - name: echo "good, tomcat is running ..."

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
    - name: /usr/java/latest/bin/jstack -J-d64 /usr/java/latest/bin/java tomcat.core > {{ jira }}_{{ host }}_{{ now }}-threaddump.txt
    - cwd: /data/tomcat/temp/{{ now }}

toss_thread_dump:
  cmd.run:
    - name: toss {{ jira }}_{{ host }}_{{ now }}-threaddump.txt
    - cwd: /data/tomcat/temp/{{ now }}

heap_dump_from_core:
  cmd.run:
    - name: /usr/java/latest/bin/jmap -dump:format=b,file={{ jira }}_{{ host }}_{{ now }}-heapdump.hprof /usr/java/latest/bin/java tomcat.core
    - cwd: /data/tomcat/temp/{{ now }}

toss_heap_dump:
  cmd.run:
    - name: toss {{ jira }}_{{ host }}_{{ now }}-heapdump.hprof
    - cwd: /data/tomcat/temp/{{ now }}


{% else %}
tomcat_not_running:
  cmd.run:
    - name: echo "tomcat is not running ..."

{% endif %}

