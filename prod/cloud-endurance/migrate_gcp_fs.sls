# State to mount the /data directory on the instance


{% set mount_point = "/data" -%}
{% set device = "/dev/xvdf" -%}

migrate_gcp_fs_cryptsetup_mount:
  mount.mounted:
    - name: {{ mount_point }}
    - device: {{ device }}
    - mkmnt: True
    - persist: False
    - dump: 1
    - fstype: xfs
    - pass_num: 2
    - failhard: True
