{% set host = salt['grains.get']('host') %}

{% set now = salt['cmd.run']('date +"%m-%d-%Y_%H-%M"') %}
/data/rca/{{ now }}:
   file.directory:
     - user: root
     - group: root
     - dir_mode: 755
     - makedirs: True

collect_top_threads:
  cmd.run:
    - name: ps -eLF | sed -e 's/ .*//' | sort | uniq -c | sort -nr|head -10 | tee /data/rca/{{ now }}/{{ host }}_top_threads_by_prog.log
    - output_loglevel: quiet

toss_top_threads_log:
  cmd.run:
    - name: toss {{ host }}_top_threads_by_prog.log
    - cwd: /data/rca/{{ now }}
    - output_loglevel: quiet

collect_same_day_logs:
  cmd.run:
    - name: find /data/*/log? -name *.log -mtime -1 -exec cp {} /data/rca/{{ now }} \;
    - output_loglevel: quiet



