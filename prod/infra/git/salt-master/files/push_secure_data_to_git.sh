#!/usr/bin/env bash

#set defaults
DIR=/data/salt/_a_binaries
MESSAGE="Scheduled commit of secure data"

# -L copy files, not symbolic links
# -p save src timestamps

#copy salt config for safety
cp -rfLp /etc/salt ${DIR}/etc_salt

# copy over ssl directory should it exist

# reset the cp alias to avoid the prompts
if [ -d /etc/ssl/certs ]; then
    cp -Lprf /etc/ssl/certs ${DIR}/etc_ssl_certs
fi

#backup method to collect pillar info
mkdir -p ${DIR}/pillar
cp -rfLp /srv/pillar/* ${DIR}/pillar

# force perms on directory
cd ${DIR}
chgrp -R devops ${DIR}

#push to git
git pull aws master
git add -A
git commit -m "${MESSAGE}"
git push aws master

#TODO add to gcp git also
#git push gce master
