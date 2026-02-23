#!/bin/bash

if [[ $# -lt 1 ]]; then
  echo "Must pass the full path to output file"
  exit 1
fi

VERSION_FILE=$1

cat << EOF > $VERSION_FILE
{ 
  "version": { 
    "version": "$(rpm -q --queryformat '%{VERSION}' nginx)", 
    "build": "$(rpm -q --queryformat '%{RELEASE}' nginx)" 
  } 
}
EOF
