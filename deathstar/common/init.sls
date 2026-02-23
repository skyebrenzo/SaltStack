include:
  - common.selinux
  - common.hostname
  - common.repo
  - common.time
  - common.ipv6


net_tools_install:
  pkg.installed:
    - name: net-tools

wget_install:
  pkg.installed:
    - name: wget
