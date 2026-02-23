/etc/cloud/cloud.cfg:
  file.append:
    - template: jinja
    - text:
      - 'preserve_hostname: true'

remove_lines:
  cmd.run:
    - name: sed -i '/- set_hostname/d' /etc/cloud/cloud.cfg

remove_lines2:
  cmd.run:
    - name: sed -i '/- update_hostname/d' /etc/cloud/cloud.cfg
