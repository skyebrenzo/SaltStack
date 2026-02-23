{% set wenger_dir = '/data/utils' %}

{% set wenger_version = salt['cmd.run']('rpm -q --queryformat "%{VERSION}\n" symphony-wenger') %}

{% if '1.55.3' in wenger_version or '1.55.4' in wenger_version or '1.55.5' in wenger_version %}

copy_wenger_wrapper_script:
  file.managed:
    - name: {{ wenger_dir }}/run_migration.sh
    - source: salt://wenger/files/run_migration.sh
    - user: root
    - group: root
    - mode: 0755
    - template: jinja

run_wenger_mentions_script:
  cmd.run:
    - name: cd {{ wenger_dir }}; ./run_migration.sh {{ wenger_dir }}
    - bgFalse: True
    - onlyif: |
        ! [ -f {{ wenger_dir }}/logs/wenger-mentions-status.log ]

{% endif %}
