
{% if salt.cmd.run('mount | grep xvdf') == False %}
mkfs:
  cmd.run:
    - name: mkfs.ext4 /dev/xvdf
{% endif %}

{% if salt.cmd.run('df -h | grep /data') == False %}
/data:
  mount.mounted:
    - device: /dev/xvdf
    - fstype: ext4
    - mkmnt: True
    - persist: True
    - mount: True
    - opts:
      - defaults
{% endif %}
