{% set install_remediation = salt['grains.get']('install_remediation', True) %}
{% set install_firehose = salt['grains.get']('install_firehose', True) %}

symphony_install_firehose_value:
  cmd.run:
    - name: echo "fire_value:"" {{ install_firehose }}"

{% if install_remediation == True %}
symphony_install_infobarrier_remediation:
  cmd.run:
    - name: echo "remediation - hi there"
{% endif %}

{% if install_firehose == True %}
symphony_install_firehose:
   cmd.run:
    - name: echo "firehose - hi there"
{% endif %}

