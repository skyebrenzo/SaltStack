#!/usr/bin/env bash

SERVICE="tomcat"
PID=$(ps -ef | grep $SERVICE | grep java | awk ' { print $1, $2 } ' | grep $SERVICE | awk ' { print $2 } ')
DATE=$(date +%F_%R)
HOSTNAME=$(hostname)

n=0
until [ $n -ge 5 ]
do
  /usr/java/latest/bin/jstack -F $PID > /data/tomcat/logs/"thread_dump.$PID.$HOSTNAME.$DATE".txt && break  # substitute your command here
  n=$[$n+1]
  sleep 15
done
sudo /sbin/toss /data/tomcat/logs/"thread_dump.$PID.$HOSTNAME.$DATE".txt
