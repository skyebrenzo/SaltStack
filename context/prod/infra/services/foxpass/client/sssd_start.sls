sssd_service_start:
  service.running:
    - name: sssd
    - enable: True
