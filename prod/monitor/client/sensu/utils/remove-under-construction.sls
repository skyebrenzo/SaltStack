{% set under_construction = salt['grains.get']('under_construction', false) -%}

{% if under_construction %}
remove_under_construction:
  cmd.run:
    - name: salt-call grains.delkey under_construction
{% endif %}
