#!/usr/bin/env bash

# sleep for random time, max being 3600 seconds (1 hour) here
sleep $[ ( $RANDOM % 3600 )  + 1 ]s

getent passwd foxpass.monitoring

if [ $? == 0 ];
then
   echo "found foxpass.monitoring account in ldap"
   exit 0
else
    echo "couldn't find foxpass.monitoring account in ldap, host may have connection problems to foxpass ldap"
    exit 1
fi
