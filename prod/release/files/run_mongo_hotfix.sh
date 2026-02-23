#!/bin/bash

# Passed in param: file w path+file_name
if [ -f "$1" ]; then
  file="$1"
else
  echo "$1 file does not exist";
  exit 2;
fi

mongo_exe=/opt/mongo/bin/mongo

echo "Running MongoDB hotfix"
echo "------------------------------------------------------------------"
echo "Script to be run: $file";
echo "$mongo_exe localhost:27017/maestro --ssl --quiet $file"
answer=$($mongo_exe localhost:27017/maestro --ssl --sslAllowInvalidCertificates --quiet $file;);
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
$mongo_exe localhost:27017/maestro --ssl --sslAllowInvalidCertificates --quiet --eval "db.releases.insert({db:\"mongo\",type:\"hotfix\",name:\""$name"\",updated:NumberLong(new Date().getTime()) "${response}"})";
