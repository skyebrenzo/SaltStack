# -------------------------------------------------------------------
# Restart ELK stack in reverse order
# First bring everything down...then bring everything back up botom up
# -------------------------------------------------------------------
include:
  - elk.logstash.start
  - elk.elasticsearch.start
  - elk.kibana.start
