
tools_jail_ssh_conf:
  file.managed:
    - name: /etc/fail2ban/jail.d/jail-ssh.conf
    - source: salt://fail2ban/files/jail-ssh.conf
    - mode: 0644
    - user: root
    - group: root

# TODO: firewalld hoses allinone installs
#tools_firewalld_service:
#  service.running:
#    - name: firewalld
#    - enable: True
#    - restart: True
#    - watch:
#      - file: /etc/fail2ban/jail.d/jail-ssh.conf

# TODO: firewalld hoses allinone installs
#tools_fail2ban_service:
#  service.running:
#    - name: fail2ban
#    - enable: True
#    - restart: True
#    - watch:
#      - file: /etc/fail2ban/jail.d/jail-ssh.conf

# TODO: disable for now until we fix above
tools_firewalld_service_disable1:
  service.dead:
    - name: firewalld
    - enable: False

# TODO: disable for now until we fix above
tools_fail2ban_service_disable2:
  service.dead:
    - name: fail2ban
    - enable: False

