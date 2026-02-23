include:
  - tomcat.stop
  - symphony.wait
  - symphony.force_stop
  - symphony.uninstall_hzserver
  - common.repo
  - symphony.wait
  - tomcat.config
  - symphony.install_hzserver
  - tomcat.start

