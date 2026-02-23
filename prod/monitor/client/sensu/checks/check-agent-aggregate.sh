#!/usr/bin/env bash
#  
# NAME
#   check-agent-aggregate.sh - Query pod health check and match the searching 
#                               pattern to detect the pod is healthy
#  
# SYNOPSIS
#   check-agent-aggregate.sh    -t <timeout in second> 
#                               -u <advHearCheck URL>
#                               -j <Jq query pattern>
#                               -m <Desired match pattern>
#                               -p <print out json data>
#                               -h <print this help screen>
#
# DESCRIPTION
# Checks status of health for symphony applications through using given api 
# calls
#
#
# Date: 01/11/2019
# Author: mingchin.hsieh@symphony.com
#
#
# Example:
#      $ ./check-agent-aggregate.sh \
#          -u https://point72-test.symphony.com/agent/v3/health/extended \
#          -j '(.podConnectivity|tostring)+" "+(.ceServiceUser|tostring)+" "+(.agentServiceUser|tostring)+" "+(.encryptDecryptSuccess|tostring)' \
#          -m "true true true true"
#      Agent aggregate Ok:  1572576583
#      
#      which is equal to
#
#      $ curl -s https://point72-test.symphony.com/agent/v3/health/extended | \
#          jq '(.podConnectivity|tostring)+" "+(.ceServiceUser|tostring)+" "+(.agentServiceUser|tostring)+" "+(.encryptDecryptSuccess|tostring)'
#      "true true true true"
#
#      Anthor example:
#      $ ./check-agent-aggregate.sh \
#          -u https://hkex-na-uat-chat-glb-1.u.isym.io/rtc/cs/debug/info \
#          -j '(.sipbrs.connected|tostring)+" "+(.mbrs.connected|tostring)+" "+.version.version' \
#          -m "false true 1.55.0-296"
#      Agent aggregate Ok:  1572577576
#
#      which is equal to
#
#      $ curl -s https://hkex-na-uat-chat-glb-1.u.isym.io/rtc/cs/debug/info | \
#          jq '(.sipbrs.connected|tostring)+" "+(.mbrs.connected|tostring)+" "+.version.version'
#      "false true 1.55.0-296"
#
#
# Design decision:
#
# 1. This script need to be extensible, which means it should be able to handle 
# any kind of json format http response and match the user desired value in
# runtime without any script change.
#
# 2. Why not python script but bash? If we do it with python script, then the 
# pattern used to match (jsonpath-alike) would need to parse to jsonpath or 
# python dictionary path based syntax, not mention we have to install extra
# python library on all minions. In contrast, most minions have jq pre-installed; 
# plus future script maintainer(s) could install jq + curl and play around 
# locally. It's great for troubleshooting purpose.

# set lang
LANG=C

# get arguments

# #RED
while getopts 'u:j:m:hp' OPT; do
  case $OPT in
    t)  TIMEOUT=$OPTARG;;
    u)  URL=$OPTARG;;
    j)  JQ_PATTERN=$OPTARG;;
    m)  MATCH=\"$OPTARG\";;
    h)  hlp="yes";;
    p)  json="yes";;
    *)  unknown="yes";;
  esac
done

# usage
HELP="
    usage: $0 [ -t value -u value -j value -m value -p -h ]
        -t --> Timeout in second < value
        -u --> Health Check URL < value
        -j --> Jq query pattern < value
        -m --> Desired match pattern < value
        -p --> print out json data
        -h --> print this help screen
"

if [ "$hlp" = "yes" ]; then
    echo "$HELP"
    exit 0
fi

TIMEOUT=${TIMEOUT:=10}

PAYLOAD=""

timestamp() {
    date +"%s"
}

get_resp() {
    # get the response from curl
    resp=$(curl -s --write-out %{http_code} --max-time $TIMEOUT $URL)

    # last 3 characters of curl response above is the http response code
    http_code=${resp: -3}

    # actual response payload is response above with 3 last characters chopped off
    PAYLOAD=${resp%???}

    # echo "HTTP_CODE: $http_code"
    # echo "PAYLOAD: $payload"

    # all 4xx, 5xx, 1xx, and no connection 000 should return crtiical error
    if [ "$http_code" -ge 400 -a "$http_code" -le 505 ] || \
       [ "$http_code" -ge 000 -a "$http_code" -le 101 ]; then
        echo "Agent aggregate Critical ($http_code): " $(timestamp)
        exit 2
    fi
}

compare_json() {
    # use jq to process searching desired values by path and assemble as string
    # to match
    TO_MATCH=$(echo $PAYLOAD | jq "$JQ_PATTERN")

    # if match, then return 0 otherwise return 1 since we do get payload from
    # server just content is not right.
    if [ "$TO_MATCH" == "$MATCH" ]; then
        echo "Agent aggregate Ok: " $(timestamp)
        exit 0
    elif [ "$json" == "yes" ]; then
        echo "Agent aggreate Warning: $PAYLOAD " $(timestamp)
        exit 1
    else
        echo "Agent aggreate Warning: " $(timestamp)
        exit 1
    fi
}

main() {
    get_resp
    compare_json
}

main "$@"