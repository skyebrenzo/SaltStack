{# --------------pillar sample ------------------------------------- #}
{# pillar="{'logfile': '/var/log/secure*', 'tarfile':'secure.tar'}"  #}
{# ----------------------------------------------------------------- #}

{% set host = salt['grains.get']('host') %}
{% set logfile = salt['pillar.get']('logfile', '/var/log/secure') %}
{% set tarfile = salt['pillar.get']('tarfile', 'secure') %}

{% set now = salt['cmd.run']('date +"%Y%m%d%H%M"') %}

display_logfile:
  cmd.run:
    - name: echo "logfile :"{{ logfile }}

display_tarfile:
  cmd.run:
    - name: echo "tarfile :"{{ tarfile }}

display_collection_time:
  cmd.run:
    - name: echo "collection time:"{{ now }}

make_temp_dir:
  cmd.run:
    - name: mkdir -p /tmp/toss_logs_{{ now }}

create_tar_file:
  cmd.run:
    - name: cd /tmp/toss_logs_{{ now }}; cp -rf {{ logfile }} .; tar fvc {{ host }}-{{ now }}-{{ tarfile }} ./*; ls |egrep -v '*.tar' | xargs rm;

toss_tar_file:
  cmd.run:
    - name: cd /tmp/toss_logs_{{ now }}; toss {{ host }}-{{ now }}-{{ tarfile }}

