#!/usr/bin/env bash
# shellcheck disable=SC1083,SC2034,SC1091
if [ "$(whoami)" = "hbase" ]; then
  :
else
  echo "must be run as hbase user"
  exit 2
fi
source /data/hbase/.bashrc || exit 2
export HDFS_URL={{ hdfs_url }}
export TENANT={{ pod_eid }}
TS=$(date +%s)
export TS
CPU_LOAD="${1:-75%}"
export LOG_PATH="${2:-/tmp/cells-count-tenant-{{ pod_eid }}.log}"
[ -f "${LOG_PATH}" ] && mv "${LOG_PATH}" "${LOG_PATH}.lastrun"
touch "${LOG_PATH}"

TABLES=(
  bookmark-content
  ce-metrics-manifest
  hashtag-typeahead-suggestions
  last-activity-date
  lc-threadindex-v2
  symphony-message-ef-violation
  s2-object
  session
  session-user-index
  symphony-attachments
  symphony-cem
  symphony-cev
  symphony-delivery-record
  symphony-external-msg
  symphony-keystore-accountkeys-info
  symphony-keystore-cached-entities
  symphony-keystore-certs-info
  symphony-keystore-clientcerts
  symphony-keystore-contentkeys-info
  symphony-keystore-rsawrappedcontentkeys
  symphony-keystore-wrappedaccountkeys
  symphony-keystore-wrappedaccountkeys-v2
  symphony-keystore-wrappedcontentkeys
  symphony-last-read
  symphony-message-receipts
  symphony-message
  symphony-metadata-message
  symphony-notification
  symphony-presence
  symphony-relations
  symphony-retention-streams
  symphony-retention
  symphony-user-receipts
  symphony-userthreadindex
  user-activethread-rotationid-index
  user-bookmark
  user-mentions-rev
  xpod-key-request-retry
  xpod-retry
  xpod_queue
)

check_gnu_parallel_installed () {
  if yum list installed "parallel" >/dev/null 2>&1;
  then
    echo 'GNU parallel detected. Go to next step.'
  else
    echo 'GNU parallel not detected. Please install it with root.'
    echo 'For example, yum install -y parallel'
    exit 2
  fi
}

clean_the_place() {  #TODO
  rm -rf /tmp/rowcellcount/counts
  # flush hdfs inter/ space
}

count_row () {
  local table=$1
  local hbase_bin=/opt/hbase/bin/hbase
  local EVAL
  local RESULT="/tmp/rowcellcount/counts/${table}-${TS}"

  declare -A CELLS
  declare -A MAX_CELLS
  declare -A ROWS

  if ${hbase_bin} com.symphony.mapred.CellMaxCounter \
    "${table}" \
    "${HDFS_URL}///rowcellcount/inter/${table}-${TS}" \
    "file://${RESULT}" 1000000 &> "/tmp/debug.${table}"; then
      # expecting CELLS,MAX_CELLS,ROWS

      EVAL="$(awk '/CELLS|ROW/ {print $1 "[" $2 "]=" $3}' ${RESULT}/part-r-00000)"
      # if the file is empty, the table exists but count is zero
      if [ -z "$EVAL" ] ;then
        ROWS_GLOBAL=0; CELLS_GLOBAL=0; MAX_CELLS_GLOBAL=0
      else
        eval "${EVAL}"
        # row count should be the same for all cf. Let's take the max
        ROWS_GLOBAL=0
        ROWS_DETAILS=""
        for i in ${!ROWS[@]} ; do
          ((${ROWS[$i]} > ROWS_GLOBAL)) && ROWS_GLOBAL=${ROWS[$i]}
          ROWS_DETAILS+="[${i}]=${ROWS[$i]} "
        done

        # MAX_CELLS_GLOBAL is the max on all CF
        MAX_CELLS_GLOBAL=0
        MAX_CELLS_DETAILS=""
        for i in ${!MAX_CELLS[@]} ; do
          ((${MAX_CELLS[$i]} > MAX_CELLS_GLOBAL)) && MAX_CELLS_GLOBAL=${MAX_CELLS[$i]}
          MAX_CELLS_DETAILS+="[${i}]=${MAX_CELLS[$i]} "
        done

        # CELLS_GLOBAL is the sum of all CF
        CELLS_GLOBAL=0
        CELLS_DETAILS=""
        for i in ${!CELLS[@]}; do
          let CELLS_GLOBAL+=${CELLS[$i]}
          CELLS_DETAILS+="[${i}]=${CELLS[$i]} "
        done
      fi
    else
      ROWS_GLOBAL="error"; CELLS_GLOBAL="error"; MAX_CELLS_GLOBAL="error"
  fi
  

  echo "tenant=[${TENANT}] count=${ROWS_GLOBAL} (${ROWS_DETAILS}) cells=${CELLS_GLOBAL} (${CELLS_DETAILS}) max_cells=${MAX_CELLS_GLOBAL} (${MAX_CELLS_DETAILS}) table=${table}" >> "${LOG_PATH}"
}
export -f count_row
parallel_count_row () {
  echo "${TABLES[@]}" | parallel --load "$CPU_LOAD" --will-cite -d ' ' --env HDFS_URL --env TS --env LOG_PATH --env TENANT count_row
}

main () {
  check_gnu_parallel_installed
  echo "cells_count for tenant=[$TENANT] hdfs_url=[$HDFS_URL]"
  # parallel_count_row
  count_row lc-threadindex-v2
  BUFFER=$(sort -ur "${LOG_PATH}")
  echo "${BUFFER}" | grep error
  echo "${BUFFER}" | grep -v error | awk 'NR==1 || !a[$3]++' | sort -k3,3
}

main "$@"
