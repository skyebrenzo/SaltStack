{% set app_name = pillar['ensemble']['ds']['app_name'] %}

ensemble_ds_stop:
  service.dead:
    - name: {{ app_name }}