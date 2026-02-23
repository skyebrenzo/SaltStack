{% from 'common/env_vars.sls' import stype_list %}

{% set is_nginx = 'nginx' in stype_list %}
{% set is_tomcat = 'tomcat' in stype_list %}
{% set is_xpod = 'xpod' in stype_list %}


include:
  - mongodb_atlas.nop
{% if is_nginx == true or is_tomcat == true or is_xpod == true %}
  - symphony.start
{% endif %} # ends "if is_nginx|is_tomcat|is_xpod == true"