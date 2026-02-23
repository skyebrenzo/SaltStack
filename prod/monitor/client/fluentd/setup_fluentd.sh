#!/usr/bin/env bash
#
# Description: Install google-fluentd plugins
#              make necessary directories.
#
####################################################################################################

function run_command {
$1 > /dev/null
retval=$?
if [ $retval -ne 0 ]; then
   echo "[ERROR] $1 - Failed with [Exit code] " $retval
   exit 1
else
   echo "[DEBUG] [Command] $1 [Exit code] success"
fi

}

run_command "mkdir -p /var/lib/google-fluentd/pos/"
run_command "mkdir -p /etc/google-fluentd/buffer/"
run_command "/opt/google-fluentd/embedded/bin/fluent-gem install fluent-plugin-concat  -v 2.0.1"
run_command "/opt/google-fluentd/embedded/bin/fluent-gem install fluent-plugin-record-reformer -v 0.9.1 --no-document"
run_command "/opt/google-fluentd/embedded/bin/fluent-gem install fluent-plugin-gcloud-pubsub-custom -v 1.0.0 --no-document"
run_command "/opt/google-fluentd/embedded/bin/fluent-gem install influxdb -v 0.3.16 --no-document"
run_command "/opt/google-fluentd/embedded/bin/fluent-gem install fluent-plugin-influxdb -v 1.0.0.rc1 --no-document"
run_command "/opt/google-fluentd/embedded/bin/fluent-gem install fluent-plugin-json-transform -v 0.0.2 --no-document"