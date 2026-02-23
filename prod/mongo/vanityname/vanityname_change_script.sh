#!/bin/bash

MONGO_EXE=/opt/mongo/bin/mongo

check_file(){
  if [ -f "$1" ]; then
    FILE="$1"
  else
    echo "$1 file does not exist";
    exit 2;
  fi
}

pre_run_banner(){
  echo "Running MongoDB hotfix"
  echo "------------------------------------------------------------------"
  echo "Script to be run: $FILE";
  echo "$MONGO_EXE localhost:27017/maestro --ssl --quiet $FILE"
}

run_script(){
  answer=$($MONGO_EXE localhost:27017/maestro --ssl --sslAllowInvalidCertificates --quiet --eval "var newDomain = '$1'; var installKeyManager = '$2'" $FILE;);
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
}

update_mongo_releases(){
  $MONGO_EXE localhost:27017/maestro --ssl --sslAllowInvalidCertificates --quiet --eval "db.releases.insert({db:\"mongo\",type:\"hotfix\",name:\""$FILE"\",updated:NumberLong(new Date().getTime()) "${response}"})";
}

main(){
  check_file $1
  pre_run_banner
  run_script $2 $3
  update_mongo_releases
}

main $@
