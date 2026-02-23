
{% for package in ['git' ] %}
{{ package }}:
  pkg:
    - installed
{% endfor %}

#iftoprc:
#  file.managed:
#    - name: /root/.iftoprc
#    - source: salt://common/iftoprc
#    - user: root
#    - group: root
#    - mode: 644
#    - template: jinja
