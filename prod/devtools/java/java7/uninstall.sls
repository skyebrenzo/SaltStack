{#
 # Description
 #   - removes the Java package
-#}
{% from 'devtools/java/java7/vers.sls' import java_pkg %}

java_uninstall:
  pkg.removed:
    - name: {{ java_pkg }}

