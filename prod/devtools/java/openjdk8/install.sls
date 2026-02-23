{#
 # Description
 #   - installs the specified version of java
 #   - attempts to install the latest version of the package,
 #     if no version is specified
-#}
{% from 'devtools/java/openjdk8/vers.sls' import java_pkg,java_vers %}

{% if java_vers is not defined or java_vers == '' %}
java_install:
  pkg.latest:
    - name: {{ java_pkg }}
    - fromrepo: symphony_services
{% else %}
java_install_vers:
  pkg.installed:
    - fromrepo: symphony_services
    - pkgs:
      - {{ java_pkg }}: '{{ java_vers }}'
{% endif %}

