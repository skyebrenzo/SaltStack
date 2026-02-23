#!/usr/bin/bash

TYPE=${1}
if [[ ("X${TYPE}" == "Xhbase" ) || ( "X${TYPE}" == "Xhdfs" ) ]]; then
  echo "type is valid"
else
  echo "Type value should be set as '${1}', select hbase or hdfs"
  exit 1
fi

VERB="hbck"
if [[  "X${TYPE}" == "Xhdfs" ]] ; then
  VERB="fsck"
fi

DIR="/data/hadoop/datadog"
# Targets files depending on habse or hdfs selected type
FILE="${TYPE}_${VERB}_last"
FILE_LAST_TS="${TYPE}_${VERB}_last_ts"
LOGFILE="${TYPE}_${VERB}_testing.log"
TS=$(date  +%s)

# prepare needed files for datadog and operator
init(){
  mkdir -p "${DIR}"
  chown -R hadoop:dd-agent "${DIR}"
  # ensure resest values of thes 2 files
  > "${DIR}/${FILE}"
  > "${DIR}/${FILE_LAST_TS}"
  # init log file for helping  debug
  touch "${DIR}/${LOGFILE}"
  chmod -R 760 "${DIR}/${FILE}"
}

# run the hbase or hdfs fsck,  push return code into file, push the last TS into file ending by _ts
run() {
  if [[  "X${TYPE}" == "Xhbase" ]] ; then
    sudo -H -u hbase /usr/bin/bash -c 'source ~/.bashrc && /opt/hbase/bin/hbase hbck 2>&1 | grep Status:\ OK' | wc -l > "${DIR}/${FILE}"
  fi
  if [[  "X${TYPE}" == "Xhdfs" ]] ; then
    sudo -H -u hadoop /usr/bin/bash -c 'source ~/.bashrc && /opt/hadoop/bin/hdfs fsck / 2>&1 | grep Status:\ HEALTHY' | wc -l > "${DIR}/${FILE}"
  fi
  echo "${TS}" > "${DIR}/${FILE_LAST_TS}"
}


# log both $TS: $STATUS into file , then keep only last 500 lines
debug(){
 STATUS=$(cat "${DIR}/${FILE}")
 echo -n "${TS}" >> "${DIR}/${LOGFILE}"
 echo " : ${STATUS}" >> "${DIR}/${LOGFILE}"
 tail -n500 "${DIR}/${LOGFILE}" > "${DIR}/${LOGFILE}".tmp
 cat "${DIR}/${LOGFILE}".tmp  > "${DIR}/${LOGFILE}"
 rm  "${DIR}/${LOGFILE}".tmp
}

# Main
init
run
debug