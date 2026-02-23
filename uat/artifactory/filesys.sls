#######################################

# NOT IN USE, FOR TEST PURPOSES

#######################################

{% set password = salt['pillar.get']('artifactory:encryption:password') %}
{% set devname = salt['pillar.get']('artifactory:encryption:dev_name') %}
{% set volgroup = salt['pillar.get']('artifactory:encryption:vg_name') %}
{% set mountpoint = salt['pillar.get']('artifactory:encryption:mountpoint') %}

crypto_package:
  pkg:
    - name: cryptsetup
    - order: 10
    - installed

lvm2_package:
  pkg:
    - name: lvm2
    - order: 11
    - installed

dev_{{ devname }}:
  lvm.pv_present:
    - order: 12

vg{{ volgroup }}:
  lvm.vg_present:
    - devices: {{ devname }}
    - order: 13

lv{{ mountpoint }}:
  cmd.run:
    - unless: lvdisplay /dev/vg{{ volgroup}}/lv{{ volgroup }}
    - name: lvcreate -l 100%FREE -n lv{{ volgroup }} vg{{ volgroup }}
    - order: 14

enc_volume:
  cmd.run:
    - unless: cryptsetup luksUUID /dev/vg{{ volgroup }}/lv{{ mountpoint }}
    - name: echo "{{ password }}" | cryptsetup luksFormat /dev/vg{{ volgroup }}/lv{{ mountpoint }}
    - order: 15

enc_volume_open:
  cmd.run:
    - unless: stat /dev/mapper/{{ mountpoint }}
    - name: echo "{{ password }}" | cryptsetup luksOpen /dev/vg{{ volgroup }}/lv{{ mountpoint }} {{ mountpoint }}
    - order: 16

enc_volume_format:
  cmd.run:
    - unless: lsblk -f /dev/mapper/{{ mountpoint }} | grep ext4
    - name: mkfs.ext4 /dev/mapper/{{ mountpoint }}
    - order: 17

enc_volume_mount:
  mount.mounted:
    - name: /{{ mountpoint }}
    - device: /dev/mapper/{{ mountpoint }}
    - fstype: ext4
    - mkmnt: True
    - persist: False
    - order: 18
