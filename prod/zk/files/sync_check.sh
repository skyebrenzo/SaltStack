#!/bin/bash

followers=`echo mntr | nc localhost 2181 | grep zk_followers | cut -f 2`
#followers=0
sync_followers=`echo mntr | nc localhost 2181 | grep zk_synced_followers | cut -f 2`

if [[ ($followers != $sync_followers)]]; then
echo "1"
echo 'zookeeper cluster is not in-sync, validate all followers are alive'
else
echo "0"
echo 'Success, zookeeper cluster is in-sync, all followers are alive'
fi