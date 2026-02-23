{% from 'common/env_vars.sls' import java %}

{% if java == '1.8' %}
{% from 'devtools/java8/vers.sls' import java_pkg,java_vers,java_home %}
{% else %}
{% from 'devtools/java7/vers.sls' import java_pkg,java_vers,java_home %}
{% endif %}

java_test_starting:
  cmd.run:
    - name: "echo starting..."

java_test_java:
  cmd.run:
    - name: echo "java:"" {{ java }}"

java_test_java_pkg:
  cmd.run:
    - name: echo "java:"" {{ java_pkg }}"

java_test_java_vers:
  cmd.run:
    - name: echo "java:"" {{ java_vers }}"

java_test_java_home:
  cmd.run:
    - name: echo "java:"" {{ java_home }}"

java_test_stopping:
  cmd.run:
    - name: "echo stopping..."

