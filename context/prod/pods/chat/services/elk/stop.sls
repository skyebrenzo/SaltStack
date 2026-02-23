# -------------------------------------------------------------------
# Restart ELK stack in reverse order
# First bring everything down...then bring everything back up botom up
# -------------------------------------------------------------------
include:
  - elk.kibana.stop
  - elk.elasticsearch.stop
  - elk.logstash.stop
