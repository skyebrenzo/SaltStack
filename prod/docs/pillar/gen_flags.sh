#!/bin/bash

IN_DIR=$1 
OUT_DIR=$2

OUT_PILLAR_FLAGS=$OUT_DIR/flags.txt

### search for pillar flags
grep -P "^[ ]{2,2}[a-zA-Z0-9'].*" $IN_DIR/*.sls | awk -F':' '{print $2}' | tr -d "'" | tr -d ' ' | sort -u | grep -v -e '^[A-Z]' > $OUT_PILLAR_FLAGS

