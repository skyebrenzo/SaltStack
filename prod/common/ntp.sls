{% from 'common/env_vars.sls' import cloud_provider %}

{% if cloud_provider in ['aws','docker'] %}

common_ntp_chrony_service_stop:
  service.dead:
    - name: chronyd
    - enable: False

common_ntp_intall:
  pkg.installed:
    - name: ntp
    - listen_in:
        - service: ntpd

common_ntp_config:
  file.managed:
    - name: /etc/ntp.conf
    - source: salt://common/files/ntp.jinja
    - template: jinja
    - mode: 644
    - listen_in:
        - service: ntpd

common_ntp_service_start:
  service.running:
     - name: ntpd
     - enable: True

{% endif %}
