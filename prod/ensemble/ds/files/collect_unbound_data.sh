#!/usr/bin/env bash
# run script for collect-support-data of ensds nodes
# matt.joyce@symphony.com

# some useful variables
DATE=$(date +%F_%R)
HOSTNAME=$(hostname)
export TERM=vt100

# run the collect-support-data tool
su -c "/opt/unboundid-ds/bin/collect-support-data -n --script-friendly --hostname localhost --port {{ ldap_port }} --bindDN '{{ bind_dn }}' --bindPassword {{ dir_root_pw }} --securityLevel maximum" -s /bin/bash unboundid

# get's the latest timestamp of the support files in /tmp
TIMESTAMP=$(find /tmp/ | grep support-data-ds | awk -F"-" '{print $8}' | sort -r | awk 'NR==0;END{print}')

# structure of support filename
SUPPORTFILE=support-data-ds-$HOSTNAME-$TIMESTAMP-zip
echo $SUPPORTFILE

# uses toss to put support file archive in s3
/sbin/toss /tmp/$SUPPORTFILE
