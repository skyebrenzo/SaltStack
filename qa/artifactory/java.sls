{% from 'artifactory/files/vars.jinja' import java_src with context %}

wget:
   pkg.installed

download_java:
  cmd.run:
    - name: 'wget --no-cookies --no-check-certificate --header "Cookie: gpw_e24=http%3A%2F%2Fwww.oracle.com%2F; oraclelicense=accept-securebackup-cookie" "http://download.oracle.com/otn-pub/java/jdk/8u60-b27/jdk-8u60-linux-x64.rpm"' 
    - cwd: /tmp

install_java:
  cmd.run:
    - name: yum -y localinstall jdk-8u60-linux-x64.rpm
    - cwd: /tmp

/etc/profile.d/java.sh:
  file.managed:
    - source: {{ java_src }}
    - mode: 644
    - template: jinja
