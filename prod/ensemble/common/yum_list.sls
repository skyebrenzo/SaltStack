ensemble_common_yum_list_makecache:
  cmd.run:
    - name: yum makecache

ensemble_common_yum_list:
  cmd.run:
    - name: yum list | grep -B1 symphony | grep -A1 directory
