{% set wenger_dir = '/data/utils' %}

check_script_execution_status:
  cmd.run:
    - name: cd {{ wenger_dir }}; cat logs/wenger-mentions-status.log
