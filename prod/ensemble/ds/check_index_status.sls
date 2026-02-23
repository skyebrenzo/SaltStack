{% set user = pillar['ensemble']['ds']['user'] %}
{% set base_dn = pillar['ensemble']['ds']['base_dn'] %}
{% set bin_dir = pillar['ensemble']['ds']['bin_dir'] %}


ensemble_ds_check_index_status:
  cmd.run:
    - name: |
        ./dbtest list-index-status --backendid userRoot --basedn '{{ base_dn }}'
    - runas: {{ user }}
    - cwd: {{ bin_dir }}/bin
    - env:
      - TERM: 'vt100'

ensemble_ds_check_index_status_new:
  cmd.run:
    - name: |
        ./dbtest list-index-status --backendid userRoot --basedn '{{ base_dn }}' | grep NEW
        echo
        echo '------------------------------------------------'
        echo 'Above list, if any, should all be TRUST'
        echo 'See https://perzoinc.atlassian.net/wiki/display/DIR/Troubleshooting+Directory+Upgrade+Issues'
        echo '-------------------------------------------------'
        exit 1
    - runas: {{ user }}
    - cwd: {{ bin_dir }}/bin
    - env:
      - TERM: 'vt100'
    - onlyif: >
        ./dbtest list-index-status
        --backendid userRoot
        --basedn '{{ base_dn }}' |  grep NEW
