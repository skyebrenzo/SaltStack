#
# JJP: WARNING: (ES-2796) this state seems to cause a huge lag/timeout when running salt commands
#  - lag/timeout was seen on m4.2xlarge with EBS-optimized option using GP2 root volume
#  - this state has been taken out of common/init.sls
#

disable_all_ipv6:
  cmd.run:
    - name: sysctl -w net.ipv6.conf.all.disable_ipv6=1

disable_default_ipv6:
  cmd.run:
    - name: sysctl -w net.ipv6.conf.default.disable_ipv6=1
