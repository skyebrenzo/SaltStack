elk_master_sysctl_fs_file_max:
  sysctl.present:
    - name: fs.file-max
    - value: 65535

elk_master_sysctl_vm_swap:
  sysctl.present:
    - name: vm.swappiness
    - value: 1

elk_master_sysctl_vm_map:
  sysctl.present:
    - name: vm.max_map_count
    - value: 262144
