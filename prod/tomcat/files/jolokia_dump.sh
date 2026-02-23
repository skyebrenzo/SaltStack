#!/usr/bin/env bash

# generate thread dump using jolokia and output in json format
# store inside a file /data/thread_dump.(date + time).json
# timeout command after 15 seconds

timeout --signal=SIGTERM 20 curl -X POST -d \
'{ "type":"EXEC","mbean":"java.lang:type=Threading","operation":"dumpAllThreads","arguments":["true","true"]}' \
localhost:8777/jolokia | jq . > /data/"thread_dump.$(hostname).$(date +%F_%R)".json
