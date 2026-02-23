{% from 'common/env_vars.sls' import cloud_provider  %}

{% if cloud_provider == 'aws' %}

backup_current_grub:
  file.copy:
    - name: /boot/grub2/grub.cfg.orig
    - source: /boot/grub2/grub.cfg
    - preserve: True

{% if 1 == salt['cmd.retcode']('test -f /etc/default/grub.orig') %}
overwrite_grub:
  cmd.run:
    - names: sed -c -i.orig '/^GRUB\_CMDLINE\_LINUX/ s/\"$/\ net\.ifnames\=0 biosdevname\=0\"/' /etc/default/grub

update_cmdline_grub:
  cmd.run:
    - name: grub2-mkconfig -o /boot/grub2/grub.cfg

verify_minion_starts_onboot:
  cmd.run:
    - name: chkconfig salt-minion on
{% endif %}
{% endif %}
