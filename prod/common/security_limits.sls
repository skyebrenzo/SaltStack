#Add Nginx Open FileHandlers
common_security_limit:
  file.append:
    - name: /etc/security/limits.conf
    - text:
      - nginx hard nofile 65535
      - nginx soft nofile 65535
