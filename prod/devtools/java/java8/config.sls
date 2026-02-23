{#
 # Description
 #   - configures Java
-#}
{% from 'common/env_vars.sls' import user,env  %}
{% from 'devtools/java/java8/vers.sls' import java_home %}

{%  set dns_cache_ttl_seconds = 60 %}

java_test1:
  cmd.run:
    - name: echo "{{ java_home }}"

{#
 # setup alternatives links
-#}

java_alt_java:
  cmd.run:
    - name: alternatives --install /usr/bin/java java {{ java_home }}/jre/bin/java 100000

java_alt_java_reset_default:
  cmd.run:
    - name: alternatives --set java {{ java_home }}/jre/bin/java

java_alt_javaws:
  cmd.run:
    - name: alternatives --install /usr/bin/javaws javaws {{ java_home }}/bin/javaws 100000

java_alt_javaws_reset_default:
  cmd.run:
    - name: alternatives --set javaws {{ java_home }}/bin/javaws

java_atl_javac:
  cmd.run:
    - name: alternatives --install /usr/bin/javac javac {{ java_home }}/bin/javac 100000

java_alt_javac_reset_default:
  cmd.run:
    - name: alternatives --set javac {{ java_home }}/bin/javac

java_alt_jar:
  cmd.run:
    - name: alternatives --install /usr/bin/jar jar {{ java_home }}/bin/jar 100000

java_alt_jar_reset_default:
  cmd.run:
    - name: alternatives --set jar {{ java_home }}/bin/jar

java_usr_java_default_sym_link_rm:
  cmd.run:
    - name: rm -f /usr/java/default

java_usr_java_default_sym_link:
  cmd.run:
    - name: ln -s /usr/java/latest /usr/java/default

java_usr_java_latest_sym_link_rm:
  cmd.run:
    - name: rm -f /usr/java/latest

java_usr_java_latest_sym_link:
  cmd.run:
    - name: ln -s {{ java_home }} /usr/java/latest

{#
 # setup alternatives perms
-#}

java_alt_perms:
  file.directory:
    - name: {{ java_home }}
    - dir_mode: 755
    - file_mode: 644
    - recurse:
      - mode

java_alt_perms_bin:
  cmd.run:
    - name: chmod 755 *
    - cwd: {{ java_home }}/bin

java_alt_perms_jre_bin:
  cmd.run:
    - name: chmod 755 *
    - cwd: {{ java_home }}/jre/bin

{#
 # config security limits
-#}

java_security_patch_custom:
  file.append:
    - name: /etc/security/limits.d/20-nproc.conf
    - text: |
        *          soft     nproc          65535
        *          hard     nproc          65535
        *          soft     nofile         65535
        *          hard     nofile         65535

java_security_patch_chmod:
  cmd.run:
    - name: chmod 644 /etc/security/limits.d/20-nproc.conf

{#
 # config java
-#}

java_home_bash_profile:
  file.append:
    - name: /home/{{ user }}/.bash_profile
    - text:
      - JAVA_HOME="/usr/java/latest"

java_etc_profile:
  file.managed:
    - name: /etc/profile.d/java.sh
    - source: salt://devtools/files/java_profile.jinja
    - template: jinja
    - defaults:
        java_home: '/usr/java/latest'

java_usr_lib_jvm:
  file.directory:
    - name: /usr/lib/jvm
    - user: root
    - group: root
    - dir_mode: 755

java_usr_lib_jvm_symlink:
  file.symlink:
    - name: /usr/lib/jvm/java
    - target: /usr/java/default/
    - makedirs: True

{#
 # Java 1.8 disables SSLv3 by default
 #
 # older Symphony webapps (pre-S41) uses client classes that required SSLv3 support
 #
 # this was likely due to HttpService.java as well has Kafka v8 Client classes
 # with the migration to Kafka v10 Client, we *should not* have to support SSLv3
 #
 # if backward compatibility is still needed, then uncomment the following states:
 #   - java_backward_sslv3_save
 #   - java_backward_sslv3_patch
-#}
{#
java_backward_sslv3_save:
  cmd.run:
    - name: cp -p java.security java.security.orig
    - cwd: /usr/java/jdk1.8.0_73/jre/lib/security
    - unless: test -f /usr/java/jdk1.8.0_73/jre/lib/security/java.security.orig

java_backward_sslv3_patch:
  file.managed:
    - name: /usr/java/jdk1.8.0_73/jre/lib/security/java.security
    - source: salt://devtools/java/java8/files/java.security
    - mode: 644
    - template: jinja
    - defaults:
        dns_cache_ttl_seconds: {{ dns_cache_ttl_seconds }}
-#}
java_dns_ttl_patch:
  file.managed:
    - name: /usr/java/jdk1.8.0_73/jre/lib/security/java.security
    - source: salt://devtools/java/java8/files/java.security
    - mode: 644
    - template: jinja
    - defaults:
        dns_cache_ttl_seconds: {{ dns_cache_ttl_seconds }}
