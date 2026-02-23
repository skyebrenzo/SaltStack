#!/bin/bash

path=/data/utils/migration/
mongo_exe=/opt/mongo/bin/mongo
mongo_cmd="${mongo_exe} $HOSTNAME:27017/maestro --ssl --sslAllowInvalidCertificates --sslPEMKeyFile /data/mongo/certs/mongodb.pem --sslCAFile /data/mongo/certs/mongoCA.pem"
if [[ "$MONGODB_ATLAS_ACTIVE" == "True" ]]; then
  echo "Using MongoDB Atlas host $MONGODB_ATLAS_HOSTS"
  mongo_cmd="${mongo_exe} mongodb://$MONGODB_ATLAS_HOSTS/maestro?replicaSet=$MONGODB_ATLAS_REPLICA_SET"
  mongo_credentials="--ssl --sslAllowInvalidCertificates --authenticationDatabase admin --username $MONGODB_ATLAS_USERNAME --password $MONGODB_ATLAS_PASSWORD"
fi
create_collections=/data/commons/scripts/mongo-scripts/createCollections.js
current_file=/data/utils/sbe/current_mongo.txt
target_file=/data/utils/sbe/target.txt

function dir_2_number {
  echo $1 | tr '-' ' ' | awk '{ printf "%02d%02d%02d", $1 ,$2, $3 }'
}

# Workaround for https://jira.mongodb.org/browse/SERVER-27159
# Mongo shell from 3.2 --quiet does not suppress INFO/NETWORK messages from logs, so we need to get rid of that logs before read output
function filter_mongodb_debug_messages {
    grep -vE '^[0-9]{4}-[0-9]{2}-[0-9]{2}T[0-9]{2}:[0-9]{2}:[0-9]{2}\.[0-9]{3}[+-][0-9]{4}\s+'
}

##### TODO validate the version has the right format
##### REGEX check: ^[0-9]-[0-9]-[0-9]
# Retrieve current mongo version from MongoDB
current=`$mongo_cmd $mongo_credentials --quiet --eval "if(db.releases.find({db:\"mongo\",type:\"current\"}).count() == 1) {db.releases.findOne({db:\"mongo\",type:\"current\"}).version}" | filter_mongodb_debug_messages`;
cur=$(dir_2_number $current)
target=`cat $target_file`
tar=$(dir_2_number $target)
if [ -z "$current" ]; then
  echo "Missing current version in MongoDB. Setting MongoDB current version to 0-3-0."
  # Update current version
  $mongo_cmd $mongo_credentials --quiet --eval "db.releases.insert({db:\"mongo\",type:\"current\",version:\"0-3-0\",updated:NumberLong(new Date().getTime())})";
  current="0-3-0"
  cur=000300
fi
if [ -z "$target" ]; then
  echo  "Missing target version in $target_file."
  exit 1;
fi

msg="Running MongoDB scripts from current version:$current to target version:$target."
summary=$'\n'"MongoDB migration scripts summary"$'\n'
summary+="$msg"$'\n'"List of scripts:"
echo "$msg"

cd $path;
for dir in `ls -dv */ | tr -d '/'`; do
  d=$(dir_2_number $dir)
  if [ "$d" -ge "$cur" ] && [ "$d" -le "$tar" ]; then
    success=true
    # Run all scripts inside a specific version
    for f in `ls -v $dir/*.js 2> /dev/null`; do
      if echo $f | grep -iq "rollback"; then
        # Don't run the script if it is a rollback
        true
      else
        echo "------------------------------------------------------------------"
        echo "Script to be run: $f";
        echo "$mongo_cmd --quiet $f"
        answer=$($mongo_cmd $mongo_credentials --quiet $f;);
        echo $answer;
        # Check the script's response
        response=false
        resp=`echo "$answer" | grep response`
        resperr=`echo "$answer" | grep ERROR`
        if [ -z "$resp" ]; then
          success=false
          echo "****  ERROR  ****  The output does not contain a response field."
          summary+=$'\n\t'"$f  ::  *** NO RESPONSE ***";
        elif [ -n "$resperr" ]; then
          success=false
          echo "****  ERROR FOUND IN OUTPUT ****"
          summary+=$'\n\t'"$f  ::  *** ERROR FOUND IN OUTPUT ***";
        else
          resp=`echo "$resp" | tr -d ' {}' | awk -F',' '{print $1}' | awk -F':' '{print $2}'`
          if [ $resp != true ]; then
            success=false
          else
            response=true
          fi
          summary+=$'\n\t'"$f  ::  $resp";
        fi
        # Insert script run
        name=`echo "$f" | awk -F'/' '{print $2}'`
        $mongo_cmd $mongo_credentials --quiet --eval "db.releases.insert({db:\"mongo\",type:\"script\",version:\""${dir}"\",name:\""$name"\",response:"${response}",updated:NumberLong(new Date().getTime())})";
      fi
    done

#    # Run createCollections.js after running all scripts for a specific version
#    echo "Script to be run: createCollections.js";
#    $mongo_exe $HOSTNAME:27017/maestro --ssl --quiet $create_collections;
#    summary+=$'\n\t'"createCollections.js  ::  true";

    # Validate that all the migration scripts were run successfully and then update the current version
    # Log schema update result
    $mongo_cmd $mongo_credentials --quiet --eval "db.releases.insert({db:\"mongo\",type:\"schema\",version:\""${dir}"\",response:"${success}",updated:NumberLong(new Date().getTime())})";
    if [ $success == true ]; then
      # Update current version
      $mongo_cmd $mongo_credentials --quiet --eval "db.releases.update({db:\"mongo\",type:\"current\"},{\$set: {version:\""${dir}"\", updated:NumberLong(new Date().getTime())}})";
      msg="SUCCESS - Updating MongoDB current version to $dir."
      echo $'\n'"$msg"$'\n'
      summary+=$'\n\t'"$msg";
    else
      msg="***** FAILURE ***** - MongoDB migration scripts failed. Aborting."
      echo $'\n'$'\n'"$msg"$'\n'$'\n'
      summary+=$'\n'$'\n'"$msg";
      echo "$summary"
      exit 2;
    fi
  fi
done

echo "$summary"
