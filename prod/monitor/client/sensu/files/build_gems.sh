#!/bin/sh

API_KEY=<>
REPO_URL=https://repo.symphony.com/artifactory
REPO_NAME=services/monitoring/client/
DEST=/tmp/gems
PREFIX=symphony-es
ITERATION=29
rm -rf $DEST
mkdir $DEST

curl -fsLS https://getcli.jfrog.io > /dev/null | sh
for GEM in net-ping rest-client sys-filesystem mime-types http-cookie domain_name unf unf_ext mime-types-data netrc pagerduty redphone eventmachine ffi fpm mail erubis ruby-ntlm
do
  fpm -s gem -t rpm -n $PREFIX-$GEM -x "*build_info" -x "*doc" --iteration $ITERATION $GEM
  ./jfrog rt upload $PREFIX-${GEM}* $REPO_NAME --url=$REPO_URL --apikey=${API_KEY}
  mv symphony-es* $DEST

done
chmod -R 777 $DEST
rm -rf jfrog
rm -rf $DEST