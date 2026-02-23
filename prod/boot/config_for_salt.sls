{#
 # Description
 #   - this state configures the sym-boot-salt service
 #   - systemd calls sym-boot-salt on boot after salt-minion is started
 #   - sym-boot-salt calls the boot.up salt state
 #   - boot.up does important boot-time steps
 #     (e.g. mounts /data, applies mtu patch, etc...)
-#}

{% from 'common/env_vars.sls' import env,pod_name,pod_config %}

boot_salt_sh:
  file.managed:
    - name: /etc/rc.d/init.d/sym_boot_salt
    - source: salt://boot/files/sym_boot_salt.jinja
    - template: jinja
    - mode: 755
    - defaults:
        env: {{ env }}

boot_salt_service:
  file.managed:
    - name: /usr/lib/systemd/system/sym-boot-salt.service
    - source: salt://boot/files/sym_boot_salt_service.jinja
    - template: jinja
    - backup: True
    - mode: 644

boot_salt_service_reload:
  cmd.run:
    - name: systemctl daemon-reload

boot_salt_service_enable:
  cmd.run:
    - name: systemctl enable sym-boot-salt

