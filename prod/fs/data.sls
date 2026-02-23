{% from 'common/env_vars.sls' import cloud_provider,env,stype,os,hostname,domain with context %}


#-------------------------------------------------------------------------------
# mount /data unless this server type does not have /dev/xvdf
#-------------------------------------------------------------------------------

{% if grains['stype'] != 'nameserver' %} #{

{% if cloud_provider != 'docker' %}

fs_data_mkfs:
  cmd.run:
    - name: mkfs.ext4 /dev/xvdf
    - unless: lsblk -f /dev/xvdf | egrep 'ext4|xfs|crypto_LUKS'

fs_data_mount:
  mount.mounted:
    - name: /data
    - device: /dev/xvdf
    - fstype: ext4
    - mkmnt: True
    - opts:
      - defaults

{% endif %}

fs_data_chown:
  file.directory:
    - name: /data
    - user: root
    - group: root
    - dir_mode: 755

{% endif %} #}

