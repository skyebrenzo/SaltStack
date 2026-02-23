#!/bin/bash

if [[ ${1} ]]; then
  mongo_server=$1
  echo "mongo is at ${mongo_server}"
else
  echo "ERROR: mongo server (host & port) is mandatory as the first argument to this script" 1>&2
  exit 1
fi

path=/data/utils/migration/
mongo_exe="/opt/mongo/bin/mongo --sslPEMKeyFile /data/mongo/certs/mongodb.pem --sslCAFile /data/mongo/certs/mongoCA.pem "
current_file=/data/utils/sbe/current_mongo.txt
target_file=/data/utils/sbe/target.txt

function dir_2_number {
  echo $1 | tr '-' ' ' | awk '{ printf "%02d%02d%02d", $1 ,$2, $3 }'
}

##### TODO validate the version has the right format
##### REGEX check: ^[0-9]-[0-9]-[0-9]
# Retrieve current mongo version from MongoDB
target=`cat $target_file`
tar=$(dir_2_number $target)
current="0-3-0"
cur=000300
if [ -z "$target" ]; then
  echo  "Missing target version in $target_file."
  exit 1;
fi

msg="Running MongoDB scripts from current version:$current to target version:$target."
summary=$'\n'"MongoDB migration scripts summary"$'\n'
summary+="$msg"$'\n'"List of scripts:"
echo "$msg"

cd $path;
echo '' > combined_script.js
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
	summary+=$'\n\t'"$f";
        echo "load(\"$f\")" >> combined_script.js
      fi
    done
  fi
  cur=$d
done
echo "Run all scripts"
answer=$($mongo_exe ${mongo_server}/maestro --ssl --sslAllowInvalidCertificates --quiet combined_script.js;);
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
    if echo "$resp" | grep '"response" : false'
    then
       summary+=$'\n\t'"Some script failed, check above if response not true.";
    else
       summary+=$'\n\t'"All script run success.";
    fi
fi


echo "$summary"
