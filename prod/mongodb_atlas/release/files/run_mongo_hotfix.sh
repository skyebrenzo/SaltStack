#!/bin/bash

# Passed in param: file w path+file_name
if [ -f "$1" ]; then
  file="$1"
else
  echo "$1 file does not exist";
  exit 2;
fi

mongo_exe=/opt/mongo/bin/mongo
database="maestro"
mongo_options="--ssl --sslAllowInvalidCertificates --quiet"
mongo_uri="localhost:27017/${database}"

# If you plan to run this shell script when the Pod is using MongoDB Atlas,
# you have to set 5 environment variables:
# * MONGODB_ATLAS_ACTIVE (the value "True" activates MongoDB Atlas usage)
# * MONGODB_ATLAS_HOSTS
# * MONGODB_ATLAS_REPLICA_SET
# * MONGODB_ATLAS_USERNAME
# * MONGODB_ATLAS_PASSWORD
#
# When running this script from Salt, the state should already provide this
# to this script.
if [[ "$MONGODB_ATLAS_ACTIVE" == "True" ]]; then
  echo "Using MongoDB Atlas hosts: $MONGODB_ATLAS_HOSTS"

  # When using MongoDB Atlas, a different mongo-shell is installed in the Pod.
  # Here we explicity set that installation.
  # adding invalidcert
  mongo_exe="/usr/bin/mongo"
  mongo_uri="mongodb://${MONGODB_ATLAS_HOSTS}/${database}?replicaSet=${MONGODB_ATLAS_REPLICA_SET}"
  mongo_options="-ssl --sslAllowInvalidCertificates --authenticationDatabase admin --username ${MONGODB_ATLAS_USERNAME} --password ${MONGODB_ATLAS_PASSWORD} --quiet"
fi

mongo_cmd="${mongo_exe} ${mongo_uri} ${mongo_options}"

echo "Running MongoDB hotfix"
echo "------------------------------------------------------------------"
echo "Script to be run: $file";
echo "${mongo_cmd} $file"
answer=$(${mongo_cmd} $file;);
echo $answer;
resp=`echo "$answer" | grep response`
if [ -z "$resp" ]; then
  echo "****  ERROR  ****  The output does not contain a response field."
else
  resp=`echo "$resp" | tr -d ' {}' | awk -F',' '{print $1}' | awk -F':' '{print $2}'`
  if [ $resp != true ]; then
    success=false
  else
    response=",response:true";
  fi
fi

# Insert script run
name=`echo "$file" | awk -F'/' '{print $5}'`
${mongo_cmd} --eval "db.releases.insert({db:\"mongo\",type:\"hotfix\",name:\""$name"\",updated:NumberLong(new Date().getTime()) "${response}"})";
