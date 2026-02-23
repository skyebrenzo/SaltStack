#!/bin/bash

TOP=..
PODS_LIST="policies_pods_list.txt"
POLICIES_DIR=$TOP/policies

function usage() {
  echo "$0 <ENV> <CMD>"
  echo
  echo "ENV:  dev | qa | uat | stage | prod"
  echo
  echo "CMD:"
  echo "   create   - creates policy files for all PODs"
  echo "   cat      - outputs policy files for all PODs"
  echo "   load     - loads policy files for all PODs"
  echo
}

function create_policies() {
  echo "Creating policy files..."
  for pod in `cat $PODS_LIST`
  do
    echo "-----"
    echo $pod
    rm -f $POLICIES_DIR/$pod.json
    echo -e "path \"secret/$ENV/boot/$pod\" {\n  policy = \"read\"\n}" >> $POLICIES_DIR/$pod.json
    echo -e "path \"secret/$ENV/pods/pod_defaults\" {\n  policy = \"read\"\n}" >> $POLICIES_DIR/$pod.json
    echo -e "path \"secret/$ENV/pods/$pod\" {\n  policy = \"read\"\n}" >> $POLICIES_DIR/$pod.json
    echo -e "path \"secret/$ENV/pods/$pod/*\" {\n  policy = \"read\"\n}" >> $POLICIES_DIR/$pod.json
    echo -e "path \"secret/$ENV/common/*\" {\n  policy = \"read\"\n}" >> $POLICIES_DIR/$pod.json
  done
}

function cat_policies() {
  for pod in `cat $PODS_LIST`
  do
    echo "-----"
    echo $pod
    cat $POLICIES_DIR/$pod.json
  done
}

function load_policies() {
  echo "Loading policy files..."
  for pod in `cat $PODS_LIST`
  do
    echo "-----"

    # load pod-specific policy
    POLICY_NAME=$pod
    echo "policy: $pod"
    vault policy-write $POLICY_NAME $POLICIES_DIR/$pod.json

    # map pod-specific policy to vault app-id/user-id
    APP_ID=$(echo -n "SYM-APP-$pod" | md5sum | awk '{print $1}')
    USER_ID=$(echo -n "SYM-USER-$pod" | md5sum | awk '{print $1}')
    echo "app: $APP_ID / user: $USER_ID"
    vault write auth/app-id/map/app-id/$APP_ID value=$POLICY_NAME display_name=$POLICY_NAME
    vault write auth/app-id/map/user-id/$USER_ID value=$APP_ID
  done
}

function main() {
  ENV=$1
  CMD=$2

  if [ "$#" -ne 2 ]
  then
    usage
    exit 1
  fi

  if [ "$CMD" == "create" ]
  then
    create_policies
  elif [ "$CMD" == "cat" ]
  then
    cat_policies
  elif [ "$CMD" == "load" ]
  then
    load_policies
  else
    usage
    exit 1
  fi
}

main $*
