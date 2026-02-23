{%  set packages= ['symphony-es-toss'] %}

{% for package in packages %}
{{ package }}:
  pkg:
    - latest
{% endfor %}
