{#
 # Description
 #   - removes the Java package
 #   - java-1.8.0-oraclejdk rpm doesn't clean files when rpm is erased
 #     so, we manually remove /usr/java/jdk1.8.0_73
-#}
{% from 'devtools/java/openjdk8/vers.sls' import java_pkg,java_home %}

java_uninstall:
  pkg.removed:
    - name: {{ java_pkg }}

java_unistall_dependencies:
  pkg.removed:
    - name: "copy-jdk-configs.noarch"

{% if java_home is defined and java_home.startswith('/usr/java') %}
java_uninstall_clean_files:
  cmd.run:
    - name: rm -rf {{ java_home }}
{% endif %}

