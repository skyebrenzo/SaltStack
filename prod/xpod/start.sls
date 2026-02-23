
{% set xpod_server = salt['grains.get']('xpod_server', False) %}
{% set xpod_client = salt['grains.get']('xpod_client', False) %}

{% if xpod_server %}
symphony_xpod_start_server:
  service.running:
    - name: xpod-server
    - enable: True
{% endif %}

{% if xpod_client %}
symphony_xpod_start_client:
  service.running:
    - name: xpod-client
    - enable: False
{% endif %}

