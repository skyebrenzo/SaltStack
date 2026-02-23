
#------------------------------------------------------------------------------
# setup common packages
#------------------------------------------------------------------------------
{% if grains['osrelease'] == '6.5' %}
{%  set packages = ['epel-release','unzip','screen','lsof','iotop','wget','bind-utils','telnet','ksh',
     'yum-plugin-versionlock','cryptsetup-luks', 'zeromq', 'python2-pip',
     'python-virtualenv', 'htop', 'sysstat', 'strace', 'vim-enhanced'] %}
{% else %}
{%  set packages= ['epel-release', 'unzip', 'screen', 'tmux', 'lsof', 'iotop', 'iftop', 'nmap-ncat', 'wget', 'gdb',
     'bind-utils', 'telnet','ksh', 'vim-enhanced', 'htop', 'sysstat', 'strace', 'python2-psutil',
     'whois', 'yum-plugin-versionlock', 'net-tools', 'jq', 'python2-pip',
     'python-virtualenv', 'zeromq', 'python2-demjson'] %}
{% endif %}

{% for package in packages %}
{{ package }}:
  pkg:
    - latest
{% endfor %}

at:
  pkg:
    - latest

atd:
  service.running:
    - enable: True

iftoprc:
  file.managed:
    - name: /root/.iftoprc
    - source: salt://common/iftoprc
    - user: root
    - group: root
    - mode: 644
    - template: jinja

{% if grains['osfinger'] == "CentOS Linux-7" %}

{% for centos7_package in ['psmisc'] %}
{{ centos7_package }}:
  pkg:
    - latest
{% endfor %}

{% endif %}
