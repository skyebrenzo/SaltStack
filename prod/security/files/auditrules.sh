#!/bin/bash

#we run the audit for yesterday and look for new entries. NOTE: "yesterday" is a keyword in ausearch

filename=`/usr/bin/hostname`_"keyaccess"_`/usr/bin/date +"%Y-%m-%d_%H:%M:%S"`".audit"
filename2=`/usr/bin/hostname`_"contentaccess"_`/usr/bin/date +"%Y-%m-%d_%H:%M:%S"`".audit"
auditlogdir="/data/audit"

/usr/sbin/ausearch -k masterkey-accessed -i -ts yesterday -te yesterday > $auditlogdir/$filename
/usr/sbin/ausearch -k contentexport-accessed -i -ts yesterday -te yesterday > $auditlogdir/$filename2

/usr/bin/curl -u {{ master_user }}:{{ master_key }} -T $auditlogdir/$filename sftp://{{ sftp_url }} -k
/usr/bin/curl -u {{ master_user }}:{{ master_key }} -T $auditlogdir/$filename2 sftp://{{ sftp_url }} -k

#clears out existing auditctl
/usr/sbin/auditctl -D

#Since we have this 1 file only in directory, we hard coded the path
/usr/sbin/auditctl -w /data/utils/conf/hsm.jck -p wrax -k masterkey-accessed

# Now we reset the rule to catch for any new jck files for the next audit round
# read in any new jck files from /data/tomcat/config
# we exlude cases where the "unset" auid is present because it is tomcat reading the keystore which is part of normal operations.

while read line; do
/usr/sbin/auditctl -w $line -p wrax -k masterkey-accessed -F auid!=unset
done << EOF
$(/usr/bin/ls /data/tomcat/config/*jck* -1)
EOF

set $(grep contentexport /etc/passwd | awk -F':' '{print $1, $3;}') dummy
ce_name=$1
ce_id=$2
ce_exclude=
key=contentexport-accessed
if [ ! "$ce_name" = "dummy" ]; then
  #
  # Filter out access by $PODNAME-contentexport if such id is found in /etc/passwd.
  #
  ce_exclude="-F auid!=$ce_id"
  #
  # Use a different key so we can tell if there was such filter used or not.
  #
  key=contentexport-accessed-filtered
fi

# We keep watch on the content export directory as well
/usr/sbin/auditctl -w /data/sftp/retention/ -p wrax -k $key $ce_exclude
