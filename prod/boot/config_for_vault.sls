{#
 # Description
 #   - this state configures the sym-boot-vault service
 #   - systemd calls sym-boot-vault on boot after networking is up
 #   - sym-boot-vault calls out to vault and retrieves the
 #     decryption keys necessary to mount /data
 #   - we use Vault's App-Id authentication backend
 #   - the App-Id is known by Salt and placed in /etc/init.d/sym_boot_vault
 #   - the User-Id should come from Machine-unique UUID, but currently
 #     it is also known by Salt and placed in /etc/profile.d/sym_boot_vault.sh
 #   - Vault is in Alpha testing and so this service is disabled by default
-#}

{% from 'common/env_vars.sls' import env,pod_name,pod_config %}

{% set boot_app_id = salt['pillar.get'](pod_config + ':boot_app_id') %}
{% set boot_user_id = salt['pillar.get'](pod_config + ':boot_user_id') %}

boot_vault_jq:
  pkg:
    - name: jq
    - installed

boot_vault_profile:
  file.managed:
    - name: /etc/profile.d/sym_boot_vault.sh
    - source: salt://boot/files/sym_boot_vault_profile.jinja
    - template: jinja
    - mode: 644
    - defaults:
        pod_name: {{ pod_name }}
        pod_env: {{ env }}
        user_id: {{ boot_user_id }}

boot_vault_exe:
  file.managed:
    - name: /etc/rc.d/init.d/sym_boot_vault
    - source: salt://boot/files/sym_boot_vault.jinja
    - template: jinja
    - mode: 755
    - defaults:
        app_id: {{ boot_app_id }}

boot_vault_service:
  file.managed:
    - name: /usr/lib/systemd/system/sym-boot-vault.service
    - source: salt://boot/files/sym_boot_vault_service.jinja
    - template: jinja
    - backup: True
    - mode: 644

boot_vault_service_reload:
  cmd.run:
    - name: systemctl daemon-reload

boot_vault_service_enable:
  cmd.run:
    - name: systemctl disable sym-boot-vault

