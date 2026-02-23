{% set base_image = salt['grains.get']('base_image', '')  %}

{% if not base_image.startswith('symphony-os') %}
non_symphony_base_image:
  cmd.run:
    - name: echo "Base Image is not a Symphony OS"

include:
  - symphony_os
{% endif %}
