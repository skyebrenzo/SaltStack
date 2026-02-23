#!/usr/bin/env bash

# This script is a wrapper for hbcmd.py snapshot command, by Jerome Park
# hbcmd.py is versioned in DevOps-Salt at salt/prod/hadoop/files/hbcmd.py
# Doc: https://perzoinc.atlassian.net/wiki/spaces/ES/pages/1047102038/HBase+Commander+-+hbcmd.py
#
# To install both hbcmd.py and hbase_snapshot_all.sh scripts on your pod:
# salt $MINION state.sls hadoop.hbcmd saltenv=$SALT_ENV
#
# Default scripts location on pod: /data/bin/

help(){
  echo
  echo "usage: $0 --suffix SUFFIX"
  echo
  echo "Snapshot all HBase tables from all HBase namespaces"
  echo "No snapshot is done for namespace 'hbase' "
  echo
  echo "arguments:"
  echo "--suffix SUFFIX         Suffix to compose the end of the snapshot name. Example: 2020-07-22"
}

snapshot_all_namespaces(){
  local namespaces=()

  echo "Getting list of namespaces from HBase"
  for ns in `/data/bin/hbcmd.py namespace --list-namespaces`; do
    if [[ ${ns} != 'hbase' ]]; then
      namespaces+=${ns}
    else
      echo "No snapshot will be done for namespace 'hbase'"
    fi
  done

  for ns in "${namespaces[@]}"; do
    echo -e "\nSnapshots from namespace: ${ns}\n"
    /data/bin/hbcmd.py snapshots --suffix ${suffix} --namespace ${ns} --snapshot-tables
  done
}

main(){
  while true; do
    case "$1" in
      -h | --help )
      help
      exit 1
      ;;
      --suffix )
      local readonly suffix="$2"
      shift 2
      ;;
      * )
      break
      ;;
    esac
  done

  if [[ -z "${suffix}" ]]; then
    help
    exit 1
  fi

  snapshot_all_namespaces

  echo -e "\nSnapshots from all HBase namespaces created."
}

main $*