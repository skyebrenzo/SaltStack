{#
 # Description
 #   - configures Java
-#}
{% from 'common/env_vars.sls' import user,env  %}
{% from 'devtools/java/openjdk8/vers.sls' import java_home %}

# ESS-2208-Enable-Java-DNS-Cache-TTL
{% if env in ['dev','qa']  %}
{%  set dns_cache_ttl_seconds = 60 %}
{% else %}
{%  set dns_cache_ttl_seconds = -1 %}
{% endif %}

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
    
