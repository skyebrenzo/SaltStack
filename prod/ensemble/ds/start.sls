{% set app_name = pillar['ensemble']['ds']['app_name'] %}

ensemble_ds_start:
  service.running:
    - name: {{ app_name }}
    - enable: True
    - restart: True