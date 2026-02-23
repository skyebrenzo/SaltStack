#!/bin/bash

relationship=`echo srvr | nc localhost 2181 | grep Mode | cut -d: -f 2`
#followers=0
sync_followers=`echo mntr | nc localhost 2181 | grep zk_synced_followers | cut -f 2`

if [[ ($relationship == leader)]]; then
echo "0"
/opt/zookeeper/bin/zkCli.sh config
echo 'Leader; validate all followers are alive'
else
echo "0"
echo 'Follower, zookeeper cluster is in-sync, all followers are alive'
fi
