# -------------------------------------------------------------------
# Restart ELK stack, bottom up
# -------------------------------------------------------------------
include:
  - pods.chat.services.elk.stop
  - pods.chat.services.elk.start
