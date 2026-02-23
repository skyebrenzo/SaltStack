#!/usr/bin/env bash
#  
#  NAME
#    check-healthcheck.sh - A sensu check for monitoring health of apps using the advHealthCheck api
#  
#  SYNOPSIS
#     check-healthcheck.sh <advHearCheck URL>
#
#  DESCRIPTION
#  Checks status of health for symphony applications through using the /advHealthCheck api calls
#
#  Date: 4/28/2015
#  Author: sushil@symphony.com
#  Usage example: ./check-healthcheck.sh https://dev6-biggun2.symphony.com:8483/datafeed/jersey/advHealthCheck
###############################################################################################################

#command to execute
COMMAND="curl -silent --request GET"


#URL as argument
function checkArgs()
{
  if [[ $# -ne 1 ]]; then
        echo "Usage: ./check-healthcheck.sh <HealthCheck URL> "
        exit 2
  fi
}
#get the timestamp
function timestamp() {
  date +"%s"
}
#Main program to handle sensu specific outputs
function main()
{
  checkArgs "$@"
  filename=.$( echo $1 |awk -F/ '{print $4}' )
#TODO: Need to get the correct metric name after we decide on one
  metricname=$( echo $1 |awk -F/ '{print $3}' ).app$filename
  $COMMAND $1 > $filename
  status=$( cat $filename |grep -Po '^{"status":"\K.*?(?=")' )
#Spit out the check output
# Graphite PlainText Format: <metric> <value> <timestamp>
  if [ "$status" == "UP" ]; then
    echo "$metricname Ok: Status is $status " $(timestamp)
    exit 0
  elif [ "$status" == "DOWN" ]; then
    echo "$metricname Warning: Status is $status " $(timestamp)
    exit 1
  else
    echo "$metricname Critical: Status is $status " $(timestamp)
    exit 2
  fi

}
main "$@"