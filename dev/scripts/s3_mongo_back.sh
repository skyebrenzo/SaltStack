#!/bin/bash
set -e
# Make sure to:
# 3) Run aws configure (enter s3-authorized IAM user and specify region)
# 5) Create S3 bucket for the backups and fill it in below (set a lifecycle rule to expire files older than X days in the bucket)

ELEM=symphony-mongobackup
DBNAME=maestro
VERS=`/usr/bin/rpm -qi symphony-shared-maestro | grep Version | cut -d':' -f2`
TIME=`/bin/date +%T-%d-%m`
BACKUP=$ELEM-$VERS-$TIME.dump.gz
LATEST=$ELEM-$VERS-LATEST.dump.gz
BUCKET=symphony-dev-mongodb-backups
USER=centos
DEST=/home/$USER/mongo-tmp/
DEST_FILE=/home/$USER/mongo-tmp/mongo_hst.txt
# Tar file of backup directory
#TAR=$DEST/../$TIME.tar
MON_OPTION="--ssl --sslAllowInvalidCertificates"

function mongo_backup {
  HOST=$SALT_NODE
  echo "Backing up $VERS $HOST/$DBNAME to s3://$BUCKET/ ..local for now on $TIME";
  /bin/mkdir -p $DEST
  echo $ELEM
  /opt/mongo/bin/mongodump $MON_OPTION -h $HOST -d $DBNAME -o - | gzip -9 > $DEST/$BACKUP
  #/usr/bin/aws s3 cp - s3://$BUCKET/$HOST/$BACKUP
  #aws s3 cp $BACKUP $LATEST
  cp $DEST/$BACKUP $DEST/$LATEST
  echo $LATEST > $DEST_FILE
  echo "Backup available at $DEST https://s3.amazonaws.com/$BUCKET/$ELEM-$VERS-$TIME.tar"
}


function mongo_restore {
  HOST=$SALT_NODE
  LATEST=`cat $DEST_FILE`
  echo -n "Restore: "
  gzip -d $DEST/$LASTEST  | /opt/mongo/bin/mongorestore --host $HOST --db $DB $MON_OPTION
  #echo -n "aws s3 cp s3://$BUCKET/$HOST/$LATEST - | gzip -d  | /opt/mongo/bin/mongorestore --host $HOST --db $DB -"
}


while [[ $# -gt 0 ]]
do
key="$1"

case $key in
    -h|--hostname)
    SALT_NODE="$2"
    shift # past argument
    ;;
    -r|--restore)
    mongo_restore
    shift # past argument
    ;;
    -b|--backup)
    mongo_backup
    shift # past argument
    ;;
    *)
       echo "--restore or --backup and --hostname needed"
            # unknown option
    ;;
esac
shift


if [[ $# -lt 1 ]]; then
    echo "$0: restore or --backup and --hostname needed"
    exit 4
fi

if [[ -z "$SALT_NODE" ]]; then

    echo "$0: Missing hostname."
    exit 0
fi
done
# DB host (secondary preferred as to avoid impacting primary performance)
