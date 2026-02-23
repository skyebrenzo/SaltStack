#!/bin/bash

print_usage() {
    echo "usage:"
    echo "    $0 <backup-days-to-keep: default to 7>"
}

### MAIN starts ###
TodayDate=`date +"%Y%m%d%H%M"`
CurrentTime=`date +"%r"`
MongoBinPath="/opt/mongo/bin"
MongoHost=`hostname`
LocalBackupPath="/data/backups/mongo/dump"
LogDir="/data/logs"
LogFile="$LogDir/mongo-backup.log"
me=`whoami`
DAYS_TO_KEEP=7

if [[ $# = 1 ]]; then
    if [ "$1" -eq "$1" ] 2>/dev/null; then
        DAYS_TO_KEEP=$1
    else
        print_usage
        exit 1
    fi
fi
echo "keep $DAYS_TO_KEEP days of mongo backups"


## Empty Logfile
mkdir -p $LogDir
cat /dev/null > $LogFile

## Search for backups older than 30 days and remove it!
echo "find $LocalBackupPath -type d -ctime +${DAYS_TO_KEEP} | xargs rm -rf"
find $LocalBackupPath -type d -ctime +${DAYS_TO_KEEP} | xargs rm -rf

echo "$CurrentTime: Creating backup for $MongoHost on $TodayDate" | tee -a "$LogFile"
$MongoBinPath/mongodump --ssl --host $MongoHost --out $LocalBackupPath/$MongoHost-$TodayDate
echo "$CurrentTime: MongoDB backup completed for $MongoHost" | tee -a "$LogFile"

