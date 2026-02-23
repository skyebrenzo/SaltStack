#!/usr/bin/env bash
echo "Analytic event seed script execution STARTING"
echo '' > ${TMP_EVENT_LOG}
echo "Cleared previous tmp analytic event file located: $TMP_EVENT_LOG"
for script in ${SEED_SCRIPT_DIR}/*.js
do
  echo "Running $script"
  /opt/mongo/bin/mongo --quiet --ssl --sslAllowInvalidCertificates maestro $script >> ${TMP_EVENT_LOG}
done
echo "Analytic event seed script execution COMPLETE"