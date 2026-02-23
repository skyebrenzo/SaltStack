{% set manifest = salt['secrets.get']('JWT/manifest',output='json') %}
{% if manifest  %}
debug_1:
  cmd.run:
    - name: 'echo manifest: "{{ manifest }}"'
{% else %}
debug_2:
  cmd.run:
    - name: echo 'manifest was not found'
{% endif %}


