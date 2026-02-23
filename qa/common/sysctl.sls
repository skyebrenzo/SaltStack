
common_sysctl_file_max:
  file.append:
    - name: /etc/sysctl.conf
    - text: |
        fs.file-max = 1000000

common_sysctl_file_max_now:
  cmd.run:
    - name: sysctl -w fs.file-max=1000000

common_sysctl_core_pattern:
  file.append:
    - name: /etc/sysctl.conf
    - text: |
        kernel.core_pattern = /var/crash/core-%e-%s-%u-%g-%p-%t

common_sysconfig_daemon_core_limit:
  file.append:
    - name: /etc/sysconfig/init
    - text: |
        DAEMON_COREFILE_LIMIT='unlimited'

common_ipv4_tcp_tw_reuse:
  file.append:
    - name: /etc/sysctl.conf
    - text: |
        net.ipv4.tcp_tw_reuse = 1

net.ipv4.icmp_echo_ignore_all:
  file.append:
    - name: /etc/sysctl.conf
    - text: |
        net.ipv4.icmp_echo_ignore_all = 0

# ES-3308 causes harmless error on centos 6.5 http://wiki.libvirt.org/page/Net.bridge-nf-call_and_sysctl.conf
common_enable_core_configs:
  cmd.run:
    - name: sysctl -p
    - unless: test -f /.dockerenv  # Check to do not run sysctl in a Docker environment