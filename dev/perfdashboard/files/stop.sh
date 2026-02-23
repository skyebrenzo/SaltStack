#!/bin/bash

# Script to stop the performance-dashboard process
# @author: rsousa@daitangroup.com

# kill existing process
CURRENT_PID=$(ps -ef | fgrep 'uwsgi --ini dashboard.ini' | fgrep -v fgrep | awk '{print $2}')

echo "CURRENT_PID: $CURRENT_PID"

if [ "*$CURRENT_PID*" != "**" ]; then
  echo "Server running... killing it."
  kill -9 $CURRENT_PID;
  echo "$CURRENT_PID killed."
fi