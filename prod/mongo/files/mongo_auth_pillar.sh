#!/usr/bin/env bash
#
# Description
#
# This script takes the pod name as a parameter and generates a password and username
# for mongo's SCRAM authentication and puts it in the pod pillar file

POD_NAME="$1"
client=$(echo ${POD_NAME} | cut -d'-' -f 1)
group_name=$(echo ${POD_NAME} | cut -d'-' -f 2)
environment=$(echo ${POD_NAME} | cut -d'-' -f 3)
pod_type=$(echo ${POD_NAME} | cut -d'-' -f 4)
logical_region=$(echo ${POD_NAME} | cut -d'-' -f 5)
instance_count=$(echo ${POD_NAME} | cut -d'-' -f 6)

PILLAR_NAME="$client-$group_name-$environment-$pod_type-$logical_region-$instance_count.sls"

MONGO_USER="$client-$group_name-$environment-mng-su-root"

MONGO_PASSWORD=`openssl rand 64 -base64`

echo '  mongo_user:' ${MONGO_USER}  >> /srv/pillar/${environment}/pods/${PILLAR_NAME}
echo '  mongo_password:' ${MONGO_PASSWORD}  >> /srv/pillar/${environment}/pods/${PILLAR_NAME}