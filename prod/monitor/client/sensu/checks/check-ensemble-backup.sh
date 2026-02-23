#!/usr/bin/env bash

#-------------------------------------------------------
#  DESCRIPTION:
#	check_ensemble_backup from sensu
#
# USAGE:
# 	check_ensemble_backup [mmin] [backup_log]
#	   mmin       : default 1560 minutes (26 hours)
#	   backup_log : default /data/backup/unboundid-ds/daily/*/backup.log
#
#-------------------------------------------------------

mmin=${1:-'-1560'}
backup_log=${2:-'/data/backup/unboundid-ds/daily/*/backup.log'}
backup_success_string='The backup process completed successfully'

OK=0
WARN=1
CRITICAL=2
UNKNOWN=3

if find $backup_log -mmin $mmin | xargs grep -qh "$backup_success_string" ; then
	echo "OK last successfully daily backup less than $mmin minutes old"
	exit $OK
else
	echo "CRITICAL last successfully daily backup more than $mmin minutes old"
	exit $CRITICAL
fi

# Unknown how we arrived here
echo "UNKNOWN last successfully daily backup"
exit $UNKOWN
