{% from 'common/env_vars.sls' import java %}

{% if java == '1.8' %}
include:
  - devtools.java.java8
  - devtools.java.truststore
{% elif java == '1.7' %}
include:
  - devtools.java.java7
  - devtools.java.truststore
{% elif java == 'openjdk8' %}
include:
  - devtools.java.openjdk8
  - devtools.java.truststore
{% endif %}
