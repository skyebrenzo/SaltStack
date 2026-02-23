{% set ext_pod_id = pillar['mysql']['ext_pod_id'] %}
{% set pod_id = pillar['mysql']['pod_id'] %}

exp_eric_mysql_echo:
  cmd.run:
    - name: echo "mysql says pod_id={{ pod_id }} ext_pod_id={{ ext_pod_id }}"


