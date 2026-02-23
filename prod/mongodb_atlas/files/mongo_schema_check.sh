#!/bin/bash
# current: current schema version from mongo
# target_sbe: target version from sbe target file
# target_schema: the nearest target schema version from target_sbe in sbe migration folder
# check schema_target == current

path=/data/utils/migration/
mongo_exe=/opt/mongo/bin/mongo
current_file=/data/utils/sbe/current_mongo.txt
target_file=/data/utils/sbe/target.txt

mongo_cmd="${mongo_exe} $HOSTNAME:27017/maestro --ssl --sslAllowInvalidCertificates --sslPEMKeyFile /data/mongo/certs/mongodb.pem --sslCAFile /data/mongo/certs/mongoCA.pem"
if [[ "$MONGODB_ATLAS_ACTIVE" == "True" ]]; then
  echo "Using MongoDB Atlas host $MONGODB_ATLAS_HOSTS"
  mongo_cmd="${mongo_exe} mongodb://$MONGODB_ATLAS_HOSTS/maestro?replicaSet=$MONGODB_ATLAS_REPLICA_SET"
  mongo_credentials="--ssl --sslAllowInvalidCertificates --authenticationDatabase admin --username $MONGODB_ATLAS_USERNAME --password $MONGODB_ATLAS_PASSWORD"
fi

function dir_2_number {
  echo $1 | tr '-' ' ' | awk '{ printf "%02d%02d%02d", $1 ,$2, $3 }'
}

# Workaround for https://jira.mongodb.org/browse/SERVER-27159
# Mongo shell from 3.2 --quiet does not suppress INFO/NETWORK messages from logs, so we need to get rid of that logs before read output
function filter_mongodb_debug_messages {
    grep -vE '^[0-9]{4}-[0-9]{2}-[0-9]{2}T[0-9]{2}:[0-9]{2}:[0-9]{2}\.[0-9]{3}[+-][0-9]{4}\s+'
}

current=`$mongo_cmd $mongo_credentials --quiet --eval "if(db.releases.find({db:\"mongo\",type:\"current\"}).count() == 1) {db.releases.findOne({db:\"mongo\",type:\"current\"}).version}" | filter_mongodb_debug_messages`;
cur=$(dir_2_number $current)
if [ -z "$current" ]; then
  echo "Missing current version in MongoDB. Setting MongoDB current version to 0-3-0."
  # Update current version
  $mongo_cmd $mongo_credentials --quiet --eval "db.releases.insert({db:\"mongo\",type:\"current\",version:\"0-3-0\",updated:NumberLong(new Date().getTime())})";
  current="0-3-0"
  cur=000300
fi

# check
target_sbe=`cat $target_file`
tar_sbe=$(dir_2_number $target_sbe)
if [ -z "$target_sbe" ]; then
  echo  "Missing target version in $target_file."
  exit 1;
fi

target_schema=0-0-0
tar_schema=000000
cd $path;
for dir in `ls -dv */ | tr -d '/'`; do
  d=$(dir_2_number $dir)
  if [ "$tar_schema" -le "$d" ] && [ "$d" -le "$tar_sbe" ]; then
    target_schema=$dir
    tar_schema=$d
  fi
done

# check
echo "SBE version:    $target_sbe"
echo "current schema: $current"
echo "target schema:  $target_schema"
if [ "$cur" -eq "$tar_schema" ]; then
  echo "`hostname -s`: mongo schema version matched"
else
  echo "`hostname -s`: mongo schema version not matched"
  exit 1;
fi
