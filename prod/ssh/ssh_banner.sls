host_banner:
  file.managed:
    - name: /etc/host_banner
    - source: salt://ssh/files/host_banner.jinja
    - makedirs: True
    - mode: 0660
    - template: jinja

sshd_configuration:
  file.line:
    - name: /etc/ssh/sshd_config
    - mode: ensure
    - after: "Banner none"
    - content: "Banner /etc/host_banner"
    - backup: True