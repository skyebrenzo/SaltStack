# This is a throw away wrapper script used to move audit envents from livecurrent to audit log ES-2468

include:
# - symphony.stop
# - symphony.wait
#  - symphony.force_stop
  - tomcat.config
  - elk.logstash.stop
  - elk.logstash
#  - symphony.start
